// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.0: busca la letra sincronizada de la canción que suena en LRCLIB (lrclib.net, servicio
// gratuito y abierto, sin clave). Solo se pide con «Letra en lugar de avisos» encendido y con
// internet. Ni Spotify ni Apple Music dan la letra a otras apps. Las letras tienen derechos de
// autor: la app solo las consulta para mostrarlas; no se guardan en el repositorio.
//
// 0.9.8: para encontrar más letras se busca en varios pasos (el título exacto; sin «- Remastered»,
// «(feat. …)»; con el primer artista; búsqueda libre) y se elige la que coincide en título,
// artista y duración. Si LRCLIB solo tiene la letra sin tiempos, se muestra con tiempos
// aproximados. Lo encontrado se guarda en este iPhone (caché, para no volver a pedirlo y tenerlo
// sin datos); lo no encontrado se vuelve a buscar a las 24 h o con «Buscar letras de nuevo».
import Combine
import Foundation

/// 0.9.10: resultado de «Buscar letras de nuevo» (la búsqueda a mano), para mostrarlo bajo el botón.
enum LyricsManualSearch: Equatable {
    case idle, searching, offline, noSong, off
    case found(title: String, estimated: Bool)
    case missing(title: String)

    var message: String? {
        switch self {
        case .idle: return nil
        case .searching: return "Buscando en LRCLIB…"
        case .offline: return "Sin internet: no se pudo buscar. Prueba de nuevo con datos o Wi-Fi."
        case .noSong: return "Listo: se volverán a buscar las canciones sin letra cuando suenen."
        case .off: return "Enciende la letra (o pon el apartado «Letra» en tu diseño) para buscar."
        case .found(let t, let rough): return rough ? "Se encontró la letra de «\(t)» (aproximada, sin tiempos)." : "Se encontró la letra de «\(t)»."
        case .missing(let t): return "«\(t)» sigue sin letra en LRCLIB. Si alguien la sube, aparecerá."
        }
    }
}

final class LyricsService: ObservableObject {
    static let shared = LyricsService()

    /// Cada cuánto se vuelve a buscar una canción que no tenía letra (o solo la aproximada).
    static let retryAfter: TimeInterval = 24 * 3600
    private static let maxEntries = 400

    private struct Entry: Codable {
        var lines: [[String]]
        var synced: Bool
        var estimated: Bool
        var saved: Date
    }

    private struct Store: Codable {
        var found: [String: Entry] = [:]
        var missing: [String: Date] = [:]
    }

    private var store = Store()
    private var loaded = false
    private var currentKey = ""
    /// Cambia con cada canción: las respuestas de una búsqueda vieja se descartan.
    private var generation = 0
    private var task: URLSessionDataTask?
    /// 0.9.10: resultado de la búsqueda a mano.
    @Published private(set) var manual: LyricsManualSearch = .idle
    private var manualPending = false
    private var currentTitle = ""
    private let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 8
        c.waitsForConnectivity = false
        c.httpAdditionalHeaders = ["User-Agent": "MotoLink (https://github.com/BertilM11/cfmoto-ios)"]
        return URLSession(configuration: c)
    }()

    private var fileURL: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("letras.json")
    }

    /// Al encender o apagar la opción.
    func settingChanged(_ on: Bool) {
        DispatchQueue.main.async {
            logLine(on ? "[LETRA] opción «letra en lugar de avisos» encendida" : "[LETRA] opción de la letra apagada")
            if on {
                self.currentKey = ""
                self.trackChanged(DashState.shared.currentMusic())
            } else {
                self.cancel()
                self.currentKey = ""
                DashState.shared.setLyrics(nil)
                DashState.shared.setLyricsStatus(.idle)
            }
        }
    }

    /// 0.9.8: «Buscar letras de nuevo»: olvida las canciones sin letra (y las aproximadas) y vuelve
    /// a buscar la que suena.
    func searchAgain() {
        DispatchQueue.main.async {
            self.load()
            let missing = self.store.missing.count
            let rough = self.store.found.filter { $0.value.estimated }.count
            self.store.missing.removeAll()
            self.store.found = self.store.found.filter { !$0.value.estimated }
            self.save()
            logLine("[LETRA] buscar de nuevo: se olvidan \(missing) canciones sin letra y \(rough) aproximadas")
            let m = DashState.shared.currentMusic()
            guard DashStore.shared.config.lyricsWanted else {
                self.manual = .off
                return
            }
            guard m.available, !m.title.isEmpty else {
                self.manual = .noSong
                return
            }
            self.currentTitle = m.title
            self.manualPending = true
            self.manual = .searching
            self.currentKey = ""
            self.trackChanged(m)
            // Ya estaba guardada (letra sincronizada): no hace falta pedirla.
            if self.manualPending && self.task == nil {
                self.manualPending = false
                if let e = self.store.found[self.currentKey] {
                    self.manual = .found(title: m.title, estimated: e.estimated)
                } else {
                    self.manual = .missing(title: m.title)
                }
            }
        }
    }

    /// Cambió la canción (desde el hilo principal).
    func trackChanged(_ m: MusicSnapshot) {
        load()
        guard DashStore.shared.config.lyricsWanted, m.available, !m.title.isEmpty else {
            if !currentKey.isEmpty {
                currentKey = ""
                cancel()
                DashState.shared.setLyrics(nil)
                DashState.shared.setLyricsStatus(.idle)
            }
            return
        }
        let key = LyricsSnapshot.key(m)
        guard key != currentKey else { return }
        currentKey = key
        if !manualPending && manual != .idle { manual = .idle }
        cancel()
        let now = Date()
        if let hit = store.found[key] {
            let snap = snapshot(hit, key: key)
            DashState.shared.setLyrics(snap)
            DashState.shared.setLyricsStatus(.idle)
            if hit.estimated && now.timeIntervalSince(hit.saved) > Self.retryAfter {
                // La aproximada se muestra mientras se busca si ya hay una sincronizada.
                logLine("[LETRA] canción nueva: letra aproximada guardada; se busca si ya está sincronizada")
                start(m, key: key, keepShown: true)
            } else {
                logLine("[LETRA] canción nueva: letra ya guardada (\(hit.lines.count) líneas\(hit.estimated ? ", aproximada" : ""))")
            }
            return
        }
        DashState.shared.setLyrics(nil)
        if let when = store.missing[key], now.timeIntervalSince(when) < Self.retryAfter {
            DashState.shared.setLyricsStatus(.missing)
            logLine("[LETRA] canción nueva: ya se sabe que no tiene letra (se vuelve a buscar a las 24 h)")
            return
        }
        logLine("[LETRA] canción nueva: buscando su letra en LRCLIB")
        start(m, key: key, keepShown: false)
    }

    private func cancel() {
        generation += 1
        task?.cancel()
        task = nil
    }

    // MARK: - LRCLIB, en varios pasos

    private struct Want {
        let title: String
        let artist: String
        let album: String
        let duration: Double
        let key: String
    }

    private enum Step {
        case get(title: String, artist: String, album: String)
        case search(title: String, artist: String)
        case query(String)
    }

    private func start(_ m: MusicSnapshot, key: String, keepShown: Bool) {
        generation += 1
        let gen = generation
        if !keepShown { DashState.shared.setLyricsStatus(.searching) }
        let want = Want(title: m.title, artist: m.artist, album: m.album, duration: m.duration, key: key)
        let clean = LyricsQuery.cleanTitle(m.title)
        let first = LyricsQuery.primaryArtist(m.artist)
        var steps: [Step] = [.get(title: m.title, artist: m.artist, album: m.album)]
        if clean != m.title || first != m.artist {
            steps.append(.get(title: clean, artist: first, album: ""))
        }
        steps.append(.search(title: clean, artist: first))
        steps.append(.query("\(clean) \(first)"))
        run(steps, want: want, gen: gen, found: [], offline: false)
    }

    /// Hace los pasos uno tras otro. En cuanto hay una letra sincronizada que encaja, termina;
    /// si no, junta las respuestas y al final elige (o usa la sin sincronizar).
    private func run(_ steps: [Step], want: Want, gen: Int, found: [LyricsQuery.Candidate], offline: Bool) {
        guard gen == generation else { return }
        if let best = LyricsQuery.pick(found, title: want.title, artist: want.artist, duration: want.duration, key: want.key),
           best.synced {
            finish(want.key, best, gen: gen, offline: false)
            return
        }
        guard let step = steps.first else {
            let best = LyricsQuery.pick(found, title: want.title, artist: want.artist, duration: want.duration, key: want.key)
            finish(want.key, best, gen: gen, offline: offline && found.isEmpty)
            return
        }
        let rest = Array(steps.dropFirst())
        guard let url = Self.url(step, duration: want.duration) else {
            run(rest, want: want, gen: gen, found: found, offline: offline)
            return
        }
        let t = session.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            if (error as? URLError)?.code == .cancelled { return }
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            var more = found
            if code == 200, let data = data { more += Self.candidates(data) }
            let noNet = error != nil
            DispatchQueue.main.async {
                // Sin internet no se siguen intentando los demás pasos.
                if noNet && more.isEmpty {
                    self.finish(want.key, nil, gen: gen, offline: true)
                } else {
                    self.run(rest, want: want, gen: gen, found: more, offline: offline || noNet)
                }
            }
        }
        DispatchQueue.main.async {
            guard gen == self.generation else { return }
            self.task = t
            t.resume()
        }
    }

    private static func url(_ step: Step, duration: Double) -> URL? {
        switch step {
        case let .get(title, artist, album):
            var c = URLComponents(string: "https://lrclib.net/api/get")
            var items = [URLQueryItem(name: "track_name", value: title), URLQueryItem(name: "artist_name", value: artist)]
            if !album.isEmpty { items.append(URLQueryItem(name: "album_name", value: album)) }
            if duration > 0 { items.append(URLQueryItem(name: "duration", value: String(Int(duration.rounded())))) }
            c?.queryItems = items
            return c?.url
        case let .search(title, artist):
            var c = URLComponents(string: "https://lrclib.net/api/search")
            c?.queryItems = [URLQueryItem(name: "track_name", value: title), URLQueryItem(name: "artist_name", value: artist)]
            return c?.url
        case let .query(q):
            var c = URLComponents(string: "https://lrclib.net/api/search")
            c?.queryItems = [URLQueryItem(name: "q", value: q)]
            return c?.url
        }
    }

    /// Respuestas de LRCLIB: un registro (/api/get) o una lista (/api/search).
    static func candidates(_ data: Data) -> [LyricsQuery.Candidate] { LyricsQuery.candidates(data) }

    private func finish(_ key: String, _ found: LyricsSnapshot?, gen: Int, offline: Bool) {
        DispatchQueue.main.async {
            guard gen == self.generation else { return }
            self.task = nil
            if let f = found {
                self.remember(key, f)
                logLine(f.estimated
                        ? "[LETRA] solo hay letra sin sincronizar: se muestra aproximada (\(f.lines.count) líneas) · LRCLIB"
                        : "[LETRA] letra sincronizada encontrada (\(f.lines.count) líneas) · LRCLIB")
            } else if offline {
                logLine("[LETRA] sin internet: no se pudo buscar la letra")
            } else {
                if self.store.found[key] == nil {
                    self.store.missing[key] = Date()
                    self.save()
                }
                logLine("[LETRA] esta canción no tiene letra en LRCLIB")
            }
            guard key == self.currentKey else { return }
            if self.manualPending {
                self.manualPending = false
                if let f = found {
                    self.manual = .found(title: self.currentTitle, estimated: f.estimated)
                } else {
                    self.manual = offline ? .offline : .missing(title: self.currentTitle)
                }
            }
            if let f = found {
                DashState.shared.setLyrics(f)
                DashState.shared.setLyricsStatus(.idle)
            } else if self.store.found[key] == nil {
                // Si había una aproximada guardada, se sigue mostrando.
                DashState.shared.setLyrics(nil)
                DashState.shared.setLyricsStatus(offline ? .idle : .missing)
            }
        }
    }

    // MARK: - Caché en el iPhone

    private func snapshot(_ e: Entry, key: String) -> LyricsSnapshot {
        let lines = e.lines.compactMap { pair -> LyricLine? in
            guard pair.count == 2, let t = Double(pair[0]) else { return nil }
            return LyricLine(time: t, text: pair[1])
        }
        var l = LyricsSnapshot(key: key, lines: lines, synced: e.synced)
        l.estimated = e.estimated
        return l
    }

    private func remember(_ key: String, _ l: LyricsSnapshot) {
        store.found[key] = Entry(lines: l.lines.map { [String(format: "%.2f", $0.time), $0.text] },
                                 synced: l.synced, estimated: l.estimated, saved: Date())
        store.missing[key] = nil
        if store.found.count > Self.maxEntries {
            let old = store.found.sorted { $0.value.saved < $1.value.saved }.prefix(store.found.count - Self.maxEntries)
            for (k, _) in old { store.found[k] = nil }
        }
        if store.missing.count > Self.maxEntries * 2 {
            let old = store.missing.sorted { $0.value < $1.value }.prefix(store.missing.count - Self.maxEntries * 2)
            for (k, _) in old { store.missing[k] = nil }
        }
        save()
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let url = fileURL, let data = try? Data(contentsOf: url),
              let s = try? JSONDecoder().decode(Store.self, from: data) else { return }
        store = s
    }

    private func save() {
        guard let url = fileURL, let data = try? JSONEncoder().encode(store) else { return }
        DispatchQueue.global(qos: .utility).async {
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    /// Para la pantalla de Música: cuántas canciones hay guardadas.
    var savedCount: Int {
        load()
        return store.found.count
    }

    // MARK: - Compatibilidad (pruebas antiguas)

    static func cleanTitle(_ t: String) -> String { LyricsQuery.cleanTitle(t) }
}
