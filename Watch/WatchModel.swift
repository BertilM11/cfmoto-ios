// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.14: el lado del reloj de WatchConnectivity: recibe el estado del iPhone y le manda los
// pedidos (si el iPhone no está a la mano, avisa).
import Foundation
import WatchConnectivity
import WatchKit

final class WatchModel: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchModel()

    @Published var linked = false
    @Published var status = ""
    @Published var sending = false
    @Published var musicTitle = ""
    @Published var musicArtist = ""
    @Published var musicPlaying = false
    @Published var musicSource = ""
    @Published var places: [WatchPlace] = []
    @Published var recent: [WatchPlace] = []
    @Published var navActive = false
    @Published var navKind = 1
    @Published var navDistance = ""
    @Published var navText = ""
    @Published var navArrival = ""
    @Published var note = ""

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(_ action: WatchAction, extra: [String: Any] = [:]) {
        WKInterfaceDevice.current().play(.click)
        var msg = extra
        msg[WatchKey.action] = action.rawValue
        let s = WCSession.default
        guard s.activationState == .activated else {
            note = "Abriendo la conexión con el iPhone…"
            return
        }
        guard s.isReachable else {
            // Sin conexión directa: queda en cola y el iPhone lo atiende al despertar.
            s.transferUserInfo(msg)
            note = "El iPhone no responde. Ábrelo o acércalo."
            return
        }
        s.sendMessage(msg, replyHandler: { reply in
            DispatchQueue.main.async {
                self.apply(reply)
                self.note = reply[WatchKey.message] as? String ?? ""
            }
        }, errorHandler: { _ in
            DispatchQueue.main.async { self.note = "No se pudo hablar con el iPhone. Abre MotoLink en el iPhone." }
        })
    }

    func go(_ p: WatchPlace) {
        send(.go, extra: [WatchKey.lat: p.lat, WatchKey.lon: p.lon, WatchKey.name: p.name])
    }

    private func apply(_ d: [String: Any]) {
        if let v = d[WatchKey.linked] as? Bool { linked = v }
        if let v = d[WatchKey.status] as? String { status = v }
        if let v = d[WatchKey.sending] as? Bool { sending = v }
        if let v = d[WatchKey.musicTitle] as? String { musicTitle = v }
        if let v = d[WatchKey.musicArtist] as? String { musicArtist = v }
        if let v = d[WatchKey.musicPlaying] as? Bool { musicPlaying = v }
        if let v = d[WatchKey.musicSource] as? String { musicSource = v }
        if let v = d[WatchKey.places] as? [[String: Any]] { places = v.compactMap(WatchPlace.init) }
        if let v = d[WatchKey.recent] as? [[String: Any]] { recent = v.compactMap(WatchPlace.init) }
        if let v = d[WatchKey.navActive] as? Bool { navActive = v }
        if let v = d[WatchKey.navKind] as? Int { navKind = v }
        if let v = d[WatchKey.navDistance] as? String { navDistance = v }
        if let v = d[WatchKey.navText] as? String { navText = v }
        if let v = d[WatchKey.navArrival] as? String { navArrival = v }
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let ctx = session.receivedApplicationContext
        DispatchQueue.main.async {
            if !ctx.isEmpty { self.apply(ctx) }
            if session.isReachable { self.send(.state) }
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        DispatchQueue.main.async { self.apply(applicationContext) }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            if session.isReachable && self.note.hasPrefix("El iPhone no responde") { self.note = "" }
        }
    }
}
