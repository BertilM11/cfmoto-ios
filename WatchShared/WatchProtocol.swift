// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.14: lo que se dicen el iPhone y el Apple Watch (WatchConnectivity). Se compila en las dos
// apps. Solo tipos de lista de propiedades (texto, números, sí/no, listas y diccionarios).
import Foundation

enum WatchKey {
    // Del reloj al iPhone.
    static let action = "accion"
    static let lat = "lat"
    static let lon = "lon"
    static let name = "nombre"

    // Del iPhone al reloj (estado).
    static let linked = "enlace"
    static let status = "estadoTexto"
    static let sending = "enviando"
    static let musicTitle = "musicaTitulo"
    static let musicArtist = "musicaArtista"
    static let musicPlaying = "musicaSonando"
    static let musicSource = "musicaFuente"
    static let places = "destinos"
    static let recent = "recientes"
    static let navActive = "navActiva"
    static let navKind = "navGiro"
    static let navDistance = "navDistancia"
    static let navText = "navTexto"
    static let navArrival = "navLlegada"
    static let navDestination = "navDestino"
    static let ok = "ok"
    static let message = "mensaje"
    static let stamp = "hora"

    // Cada destino.
    static let placeKind = "tipo"
}

enum WatchAction: String {
    case connect = "conectar"
    case disconnect = "detener"
    case playPause = "musicaPausa"
    case next = "musicaSiguiente"
    case previous = "musicaAnterior"
    case go = "ir"
    case stopRoute = "terminarRuta"
    case state = "estado"
}

/// Un destino guardado tal como viaja al reloj.
struct WatchPlace: Identifiable, Hashable {
    var name: String
    var kind: String
    var lat: Double
    var lon: Double

    var id: String { String(format: "%@|%.5f|%.5f", name, lat, lon) }

    var dictionary: [String: Any] {
        [WatchKey.name: name, WatchKey.placeKind: kind, WatchKey.lat: lat, WatchKey.lon: lon]
    }

    init(name: String, kind: String, lat: Double, lon: Double) {
        self.name = name
        self.kind = kind
        self.lat = lat
        self.lon = lon
    }

    init?(_ d: [String: Any]) {
        guard let name = d[WatchKey.name] as? String, let lat = d[WatchKey.lat] as? Double, let lon = d[WatchKey.lon] as? Double else { return nil }
        self.init(name: name, kind: d[WatchKey.placeKind] as? String ?? "star", lat: lat, lon: lon)
    }

    /// Símbolo SF para cada tipo (Casa, Trabajo, Favorito, Reciente).
    var symbol: String {
        switch kind {
        case "home": return "house.fill"
        case "work": return "briefcase.fill"
        case "recent": return "clock.arrow.circlepath"
        default: return "star.fill"
        }
    }
}

/// Símbolo SF para el próximo giro (el número es ManeuverKind del iPhone).
enum WatchManeuver {
    static func symbol(_ kind: Int) -> String {
        switch kind {
        case 2: return "arrow.up.left"
        case 3: return "arrow.turn.up.left"
        case 4: return "arrow.down.left"
        case 5: return "arrow.up.right"
        case 6: return "arrow.turn.up.right"
        case 7: return "arrow.down.right"
        case 8: return "arrow.uturn.down"
        case 9: return "arrow.triangle.turn.up.right.circle"
        case 10: return "arrow.up.left"
        case 11: return "arrow.up.right"
        case 12: return "mappin.circle.fill"
        default: return "arrow.up"
        }
    }
}
