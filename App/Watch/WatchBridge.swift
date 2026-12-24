// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.14: el iPhone atiende al Apple Watch. El reloj es un control remoto: pide conectar o
// detener el envío a la moto, controla la música e inicia la ruta a un destino guardado. Todo
// lo hace el iPhone (el reloj no se conecta a la moto). El iPhone le manda al reloj el estado:
// enlace, canción, destinos guardados y el próximo giro.
import Foundation
import Combine
import CoreLocation
import WatchConnectivity

final class WatchBridge: NSObject, WCSessionDelegate {
    static let shared = WatchBridge()

    private var session: WCSession? { WCSession.isSupported() ? WCSession.default : nil }
    private var timer: Timer?
    private var subscriptions = Set<AnyCancellable>()
    private var lastSent: [String: Any] = [:]
    /// Ruta pedida desde el reloj: al tener la vista previa, empieza la guía sola.
    private var autoStart = false

    /// Se llama al abrir la app.
    func start() {
        guard let s = session, s.delegate == nil else { return }
        s.delegate = self
        s.activate()
        // Cuando cambia algo importante se avisa enseguida; además, cada 5 s por si acaso.
        LinkModel.shared.$running.merge(with: LinkModel.shared.$broadcasting).sink { [weak self] _ in self?.push() }.store(in: &subscriptions)
        SavedPlaces.shared.$saved.sink { [weak self] _ in DispatchQueue.main.async { self?.push() } }.store(in: &subscriptions)
        NavEngine.shared.$phase.sink { [weak self] phase in
            guard let self = self else { return }
            if phase == .preview && self.autoStart {
                self.autoStart = false
                RouteManager.shared.start(NavEngine.shared)
            }
            DispatchQueue.main.async { self.push() }
        }.store(in: &subscriptions)
        let t = Timer(timeInterval: 5, repeats: true) { [weak self] _ in self?.push() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    // MARK: estado para el reloj

    func state() -> [String: Any] {
        let link = LinkModel.shared
        let music = DashState.shared.currentMusic()
        let nav = NavEngine.shared
        let places = SavedPlaces.shared
        var d: [String: Any] = [
            WatchKey.linked: link.linked,
            WatchKey.status: link.linked ? link.status : "Sin conectar",
            WatchKey.sending: link.running && link.linkStats().framesSent > 0,
            WatchKey.musicTitle: music.available ? music.title : "",
            WatchKey.musicArtist: music.available ? music.artist : "",
            WatchKey.musicPlaying: music.available && music.playing,
            WatchKey.musicSource: music.source,
            WatchKey.places: places.ordered.map { WatchPlace(name: $0.name, kind: $0.kind.rawValue, lat: $0.lat, lon: $0.lon).dictionary },
            WatchKey.recent: places.recent.prefix(5).map { WatchPlace(name: $0.name, kind: "recent", lat: $0.lat, lon: $0.lon).dictionary },
            WatchKey.navActive: nav.phase == .navigating,
        ]
        if nav.phase == .navigating {
            let g = nav.guidance
            let clock = HUDFormat.clock(g.eta)
            d[WatchKey.navKind] = g.kind.rawValue
            d[WatchKey.navDistance] = HUDFormat.distance(g.distance)
            d[WatchKey.navText] = g.text
            d[WatchKey.navArrival] = "\(clock.time) \(clock.suffix)"
            d[WatchKey.navDestination] = nav.destinationName
        }
        return d
    }

    /// Manda el estado al reloj si cambió (contexto de la app: llega aunque el reloj esté dormido).
    func push() {
        guard let s = session, s.activationState == .activated, s.isPaired, s.isWatchAppInstalled else { return }
        var d = state()
        if NSDictionary(dictionary: d).isEqual(to: lastSent) { return }
        lastSent = d
        d[WatchKey.stamp] = Date().timeIntervalSince1970
        try? s.updateApplicationContext(d)
    }

    // MARK: pedidos del reloj

    private func handle(_ message: [String: Any]) -> [String: Any] {
        let action = WatchAction(rawValue: message[WatchKey.action] as? String ?? "") ?? .state
        var note = ""
        switch action {
        case .connect:
            logLine("[RELOJ] conectar a la moto")
            LinkModel.shared.connect()
            note = "Conectando…"
        case .disconnect:
            logLine("[RELOJ] detener el envío")
            LinkModel.shared.disconnect()
            note = "Detenido"
        case .playPause, .next, .previous:
            let spotify = DashStore.shared.config.musicProvider == .spotify
            switch action {
            case .playPause: spotify ? SpotifyService.shared.toggle() : MusicService.shared.toggle()
            case .next: spotify ? SpotifyService.shared.next() : MusicService.shared.next()
            default: spotify ? SpotifyService.shared.previous() : MusicService.shared.previous()
            }
        case .go:
            guard let lat = message[WatchKey.lat] as? Double, let lon = message[WatchKey.lon] as? Double else { break }
            let name = message[WatchKey.name] as? String ?? "Destino"
            logLine("[RELOJ] ruta a \(name)")
            let engine = NavEngine.shared
            if engine.phase == .navigating { engine.cancel() }
            SavedPlaces.shared.noteUsed(name: name, lat: lat, lon: lon)
            autoStart = true
            engine.plan(toCoordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon), name: name)
            note = "Calculando la ruta a \(name)…"
        case .stopRoute:
            logLine("[RELOJ] terminar la ruta")
            NavEngine.shared.cancel()
        case .state:
            break
        }
        var reply = state()
        reply[WatchKey.ok] = true
        if !note.isEmpty { reply[WatchKey.message] = note }
        return reply
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async { self.lastSent = [:]; self.push() }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        DispatchQueue.main.async { self.lastSent = [:]; self.push() }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        DispatchQueue.main.async {
            let reply = self.handle(message)
            // Lo que cambia tras el pedido (enlace, canción) llega con el siguiente estado.
            replyHandler(reply)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.push() }
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        DispatchQueue.main.async { _ = self.handle(message) }
    }

    /// Pedidos que quedaron en cola mientras el iPhone no respondía.
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        DispatchQueue.main.async {
            _ = self.handle(userInfo)
            self.push()
        }
    }
}
