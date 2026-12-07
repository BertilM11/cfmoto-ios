// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.12: el catálogo de «Mapas» aparte (sin SwiftUI), para revisarlo en las pruebas del panel.
import Foundation

/// 0.9.11: un país del catálogo de «Mapas» (Tools/OSM/mapas.json de la rama principal).
struct MapCountry: Codable, Identifiable, Equatable {
    struct Variant: Codable, Equatable {
        var sha256: String
        var bytes: Int
    }
    var id: String
    var nombre: String
    var region: String
    var bandera: String
    var fuente: String?
    var fecha: String?
    /// Caja de los datos: lon0, lat0, lon1, lat1.
    var caja: [Double]
    var completo: Variant
    var ligero: Variant

    /// La bandera como emoji (letras regionales del código de dos letras).
    var flag: String {
        String(String.UnicodeScalarView(bandera.uppercased().unicodeScalars.compactMap { Unicode.Scalar(127_397 + $0.value) }))
    }

    func variant(light: Bool) -> Variant { light ? ligero : completo }

    func contains(lat: Double, lon: Double) -> Bool {
        caja.count == 4 && lon >= caja[0] && lon <= caja[2] && lat >= caja[1] && lat <= caja[3]
    }

    var area: Double { caja.count == 4 ? (caja[2] - caja[0]) * (caja[3] - caja[1]) : .infinity }

    /// 0.9.13: el país (los estados de Estados Unidos, las provincias de Canadá y las regiones de
    /// Brasil son del mismo país: pasar de uno a otro no es cruzar una frontera).
    var pais: String {
        if region == "Estados Unidos" && id != "us-puerto-rico" { return "Estados Unidos" }
        if region == "Canadá" { return "Canadá" }
        if id.hasPrefix("brasil-") { return "Brasil" }
        return nombre
    }
}

struct MapCatalog: Codable {
    var version: Int
    var paises: [MapCountry]

    /// El país del catálogo para ese lugar (el de caja más pequeña si varias lo tocan).
    func country(lat: Double, lon: Double) -> MapCountry? {
        paises.filter { $0.contains(lat: lat, lon: lon) }.min { $0.area < $1.area }
    }

    /// 0.9.12: las regiones en el orden de la pantalla «Mapas» (de cerca a lejos de Guatemala).
    static let regionOrder = ["Centroamérica", "Norteamérica", "Estados Unidos", "Canadá", "Sudamérica"]

    var regions: [String] {
        let all = Set(paises.map { $0.region })
        return MapCatalog.regionOrder.filter { all.contains($0) } + all.subtracting(MapCatalog.regionOrder).sorted()
    }

    /// Los países de una región por nombre; `filter` busca sin tildes ni mayúsculas.
    func countries(in region: String, filter: String = "") -> [MapCountry] {
        let f = filter.trimmingCharacters(in: .whitespaces).folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        return paises.filter { $0.region == region }
            .filter { f.isEmpty || $0.nombre.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).contains(f) }
            .sorted { $0.nombre.compare($1.nombre, locale: Locale(identifier: "es")) == .orderedAscending }
    }
}


/// 0.9.13: si un mapa cabe en el iPhone. Hace falta su tamaño dos veces (el archivo bajado y el
/// instalado) y un margen de 300 MB; al actualizar, se libera lo que ocupaba el anterior.
enum MapSpace {
    static func fits(_ bytes: Int, free: Int64?, replacing: Int = 0) -> Bool {
        guard let free = free else { return true }
        return free + Int64(replacing) >= Int64(bytes) * 2 + 300_000_000
    }
}
