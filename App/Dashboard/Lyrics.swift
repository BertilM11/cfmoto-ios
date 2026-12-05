// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.0: letra de la canción que suena, sincronizada por líneas (formato LRC). Aquí solo el
// modelo y la lectura del formato (sin red): lo usan el dibujo de la moto y las pruebas.
// La descarga está en LyricsService.swift (LRCLIB). La app no guarda letras en el repositorio.
import Foundation

struct LyricLine: Equatable {
    /// Segundo de la canción en que empieza la línea.
    var time: Double
    var text: String
}

struct LyricsSnapshot {
    /// Canción a la que pertenece (`LyricsSnapshot.key(...)`): si cambia la canción, no se muestra.
    var key: String
    var lines: [LyricLine]
    /// false: letra sin tiempos (no se muestra en la moto: no se sabría qué línea va).
    var synced: Bool
    var source = "LRCLIB"
    /// 0.9.8: letra sin sincronizar con tiempos repartidos a lo largo de la canción (se muestra
    /// marcada como «aproximada»; la línea que va es una estimación).
    var estimated = false

    /// 0.9.8: hay tiempos con los que seguir la canción (sincronizada o aproximada).
    var timed: Bool { synced || estimated }

    static func key(title: String, artist: String) -> String {
        "\(artist.lowercased())|\(title.lowercased())"
    }

    static func key(_ m: MusicSnapshot) -> String { key(title: m.title, artist: m.artist) }

    /// La línea que va en `position` (segundos): la última que ya empezó; nil antes de la primera.
    func index(at position: Double) -> Int? {
        guard timed, !lines.isEmpty else { return nil }
        var lo = 0
        var hi = lines.count - 1
        var found: Int?
        while lo <= hi {
            let mid = (lo + hi) / 2
            if lines[mid].time <= position + 0.15 {
                found = mid
                lo = mid + 1
            } else {
                hi = mid - 1
            }
        }
        return found
    }
}

enum LRC {
    /// Lee un texto LRC: «[mm:ss.xx] texto» (puede haber varias marcas por línea). Se omiten las
    /// etiquetas de información ([ar:…], [ti:…]) y las líneas vacías.
    static func parse(_ text: String) -> [LyricLine] {
        var out: [LyricLine] = []
        for raw in text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            var rest = Substring(raw)
            var times: [Double] = []
            while rest.first == "[", let close = rest.firstIndex(of: "]") {
                let tag = rest[rest.index(after: rest.startIndex)..<close]
                if let t = time(tag) { times.append(t) }
                rest = rest[rest.index(after: close)...]
            }
            let line = rest.trimmingCharacters(in: .whitespaces)
            guard !times.isEmpty, !line.isEmpty else { continue }
            for t in times { out.append(LyricLine(time: t, text: line)) }
        }
        return out.sorted { $0.time < $1.time }
    }

    /// «mm:ss», «mm:ss.xx» o «mm:ss:xx» → segundos.
    static func time(_ tag: Substring) -> Double? {
        let parts = tag.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count >= 2, let m = Double(parts[0]) else { return nil }
        var secText = String(parts[1])
        if parts.count == 3 { secText += "." + parts[2] }
        guard let s = Double(secText), m >= 0, s >= 0, s < 60 else { return nil }
        return m * 60 + s
    }
}


/// 0.9.8: en qué va la búsqueda de la letra de la canción que suena (para la moto y el iPhone).
enum LyricsStatus: Equatable {
    case idle
    case searching
    case missing
}

/// 0.9.8: cómo se busca la letra en LRCLIB para encontrar más canciones. Lógica pura (sin red):
/// la usan LyricsService y las pruebas.
enum LyricsQuery {
    /// Lo que suele sobrar en los títulos de Spotify y Apple Music para buscar la letra:
    /// «- Remastered 2011», «- En vivo», «(feat. …)», «(with …)», «[…]», «(Radio Edit)»…
    /// Se deja lo demás (por ejemplo «(Remix)», que es otra canción; la duración lo confirma).
    static func cleanTitle(_ t: String) -> String {
        var s = t
        for sep in [" - ", " – ", " — "] {
            if let r = s.range(of: sep) { s = String(s[..<r.lowerBound]) }
        }
        let drop = ["feat", "ft.", "with ", "con ", "remaster", "version", "versión", "live", "en vivo", "radio edit",
                    "edit", "explicit", "clean", "mono", "stereo", "deluxe", "bonus", "from ", "de la película", "acoustic",
                    "acústic", "sped up", "slowed"]
        var out = ""
        var depth = 0
        var group = ""
        for ch in s {
            if ch == "(" || ch == "[" {
                if depth == 0 { group = "" }
                depth += 1
                group.append(ch)
            } else if (ch == ")" || ch == "]") && depth > 0 {
                depth -= 1
                group.append(ch)
                if depth == 0 {
                    let low = group.lowercased()
                    // Los corchetes casi nunca son parte del título; los paréntesis solo se quitan si
                    // dicen algo de la lista.
                    if !(group.first == "[" || drop.contains(where: { low.contains($0) })) { out += group }
                    group = ""
                }
            } else if depth > 0 {
                group.append(ch)
            } else {
                out.append(ch)
            }
        }
        if depth > 0 { out += group }
        let clean = out.split(separator: " ").joined(separator: " ").trimmingCharacters(in: .whitespaces)
        return clean.isEmpty ? t.trimmingCharacters(in: .whitespaces) : clean
    }

    /// El primer artista de «A, B», «A & B», «A feat. B», «A x B».
    static func primaryArtist(_ a: String) -> String {
        var s = a
        for sep in [", ", " & ", " feat. ", " feat ", " ft. ", " ft ", " x ", " X ", " Featuring ", " featuring ", "; "] {
            if let r = s.range(of: sep) { s = String(s[..<r.lowerBound]) }
        }
        let t = s.trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? a : t
    }

    /// Para comparar: minúsculas, sin tildes ni signos.
    static func normalized(_ s: String) -> String {
        let folded = s.folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: Locale(identifier: "es"))
        let mapped = folded.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(mapped).split(separator: " ").joined(separator: " ")
    }

    /// Parecido entre dos títulos (0…1).
    static func titleMatch(_ a: String, _ b: String) -> Double {
        let x = normalized(cleanTitle(a))
        let y = normalized(cleanTitle(b))
        guard !x.isEmpty, !y.isEmpty else { return 0 }
        if x == y { return 1 }
        if x.contains(y) || y.contains(x) { return 0.75 }
        let tx = Set(x.split(separator: " "))
        let ty = Set(y.split(separator: " "))
        let common = Double(tx.intersection(ty).count)
        return common / Double(max(tx.count, ty.count))
    }

    /// ¿El artista de LRCLIB es el que suena? (basta con que coincida uno de los artistas)
    static func artistMatch(_ candidate: String, _ wanted: String) -> Bool {
        let c = normalized(candidate)
        let w = normalized(primaryArtist(wanted))
        guard !c.isEmpty, !w.isEmpty else { return false }
        return c.contains(w) || w.contains(c) || normalized(wanted).contains(c)
    }

    /// Una respuesta de LRCLIB.
    struct Candidate: Equatable {
        var title: String
        var artist: String
        var duration: Double
        var synced: String?
        var plain: String?
        var instrumental = false

        init(title: String, artist: String, duration: Double, synced: String?, plain: String?, instrumental: Bool = false) {
            self.title = title
            self.artist = artist
            self.duration = duration
            self.synced = synced
            self.plain = plain
            self.instrumental = instrumental
        }

        init?(json o: [String: Any]) {
            guard let t = o["trackName"] as? String ?? o["name"] as? String else { return nil }
            title = t
            artist = o["artistName"] as? String ?? ""
            duration = (o["duration"] as? Double) ?? Double((o["duration"] as? Int) ?? 0)
            synced = (o["syncedLyrics"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            plain = (o["plainLyrics"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            instrumental = (o["instrumental"] as? Bool) ?? false
        }
    }

    /// Respuestas de LRCLIB: un registro (/api/get) o una lista (/api/search).
    static func candidates(_ data: Data) -> [Candidate] {
        guard let json = try? JSONSerialization.jsonObject(with: data) else { return [] }
        if let one = json as? [String: Any] { return Candidate(json: one).map { [$0] } ?? [] }
        if let list = json as? [[String: Any]] { return list.prefix(20).compactMap { Candidate(json: $0) } }
        return []
    }

    /// La mejor letra entre varias respuestas: primero la sincronizada que mejor encaje (título,
    /// artista y duración); si ninguna, la letra sin sincronizar, con tiempos aproximados.
    static func pick(_ cands: [Candidate], title: String, artist: String, duration: Double, key: String) -> LyricsSnapshot? {
        func score(_ c: Candidate, limit: Double) -> Double? {
            guard !c.instrumental else { return nil }
            let tm = titleMatch(c.title, title)
            guard tm >= 0.5 else { return nil }
            let am = artistMatch(c.artist, artist)
            let dd = (duration > 0 && c.duration > 0) ? abs(c.duration - duration) : 0
            if duration > 0 && c.duration > 0 && dd > limit { return nil }
            // Sin el mismo artista solo si el título es igual y la duración casi exacta.
            if !am && !(tm >= 1 && duration > 0 && dd <= 2) { return nil }
            return tm * 2 + (am ? 1 : 0) - dd * 0.08
        }
        let synced = cands.filter { $0.synced != nil }
            .compactMap { c in score(c, limit: 6).map { (c, $0) } }
            .max { $0.1 < $1.1 }
        if let best = synced, let text = best.0.synced {
            let lines = LRC.parse(text)
            if lines.count >= 2 { return LyricsSnapshot(key: key, lines: lines, synced: true) }
        }
        let plain = cands.filter { $0.plain != nil }
            .compactMap { c in score(c, limit: 10).map { (c, $0) } }
            .max { $0.1 < $1.1 }
        if let best = plain, let text = best.0.plain {
            let lines = LRC.estimate(text, duration: duration > 0 ? duration : best.0.duration)
            if lines.count >= 2 {
                var l = LyricsSnapshot(key: key, lines: lines, synced: false)
                l.estimated = true
                return l
            }
        }
        return nil
    }
}

extension LRC {
    /// 0.9.8: letra sin tiempos → líneas con tiempos aproximados: se reparten entre el inicio de la
    /// voz (~8 % de la canción) y casi el final, según lo largo de cada línea. Se quitan las marcas
    /// de partes («[Coro]», «(x2)» sola…).
    static func estimate(_ plain: String, duration: Double) -> [LyricLine] {
        let texts = plain.split(whereSeparator: { $0 == "\n" || $0 == "\r" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { line in
                guard !line.isEmpty else { return false }
                if (line.hasPrefix("[") && line.hasSuffix("]")) || (line.hasPrefix("(") && line.hasSuffix(")") && line.count < 12) { return false }
                return true
            }
        guard !texts.isEmpty else { return [] }
        let total = duration > 0 ? duration : Double(texts.count) * 3.5
        let start = min(15, max(3, total * 0.08))
        let end = max(start + Double(texts.count), total * 0.94)
        let weights = texts.map { Double($0.count + 12) }
        let sum = weights.reduce(0, +)
        var t = start
        var out: [LyricLine] = []
        for (i, text) in texts.enumerated() {
            out.append(LyricLine(time: t, text: text))
            t += (end - start) * weights[i] / sum
        }
        return out
    }
}
