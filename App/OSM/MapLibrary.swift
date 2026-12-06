// SPDX-License-Identifier: AGPL-3.0-or-later
import Foundation
import CryptoKit
import SwiftUI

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
}

struct MapCatalog: Codable {
    var version: Int
    var paises: [MapCountry]

    /// El país del catálogo para ese lugar (el de caja más pequeña si varias lo tocan).
    func country(lat: Double, lon: Double) -> MapCountry? {
        paises.filter { $0.contains(lat: lat, lon: lon) }.min { $0.area < $1.area }
    }
}

/// 0.9.11: los mapas de otros países. Solo se baja el que la persona pide; se comprueba su huella
/// SHA-256 (la del catálogo de la rama principal) y que se pueda leer; se guarda en el iPhone.
final class MapLibrary: NSObject, ObservableObject, URLSessionDownloadDelegate {
    static let shared = MapLibrary()

    static let catalogURL = URL(string: "https://raw.githubusercontent.com/BertilM11/cfmoto-ios/main/Tools/OSM/mapas.json")!
    static func fileURL(_ c: MapCountry, light: Bool) -> URL {
        let v = c.variant(light: light)
        let name = light ? "\(c.id)-ligero-\(v.sha256.prefix(8)).cfmap" : "\(c.id)-\(v.sha256.prefix(8)).cfmap"
        return URL(string: "https://github.com/BertilM11/cfmoto-ios/releases/download/mapas/\(name)")!
    }
    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Mapas", isDirectory: true).appendingPathComponent("paises", isDirectory: true)
    }
    static func path(_ id: String) -> URL { folder.appendingPathComponent("\(id).cfmap") }

    struct Installed: Codable, Equatable {
        var id: String
        var sha256: String
        var bytes: Int
        var light: Bool
        var fecha: String?
    }

    private static let installedKey = "mapasPaises.v1"
    private static let catalogKey = "mapasCatalogo.v1"
    private static let lightKey = "mapasLigeros"
    private static let snoozeKey = "mapasAhoraNo"

    @Published private(set) var catalog: MapCatalog?
    @Published private(set) var installed: [Installed] = []
    @Published private(set) var progress: [String: Double] = [:]
    @Published private(set) var errors: [String: String] = [:]
    @Published private(set) var checking = false
    @Published var light: Bool = UserDefaults.standard.bool(forKey: MapLibrary.lightKey) {
        didSet { UserDefaults.standard.set(light, forKey: MapLibrary.lightKey) }
    }
    /// El país donde estás si no tienes su mapa (para ofrecerlo).
    @Published var suggestion: MapCountry?
    /// Id del mapa en uso (se actualiza al cambiar de país).
    @Published private(set) var activeID = "guatemala"

    private var session: URLSession?
    private var tasks: [Int: (country: MapCountry, light: Bool)] = [:]
    private var lastChoice = Date.distantPast

    private override init() {
        super.init()
        if let d = UserDefaults.standard.data(forKey: Self.installedKey),
           let list = try? JSONDecoder().decode([Installed].self, from: d) {
            installed = list.filter { FileManager.default.fileExists(atPath: Self.path($0.id).path) }
        }
        if let d = UserDefaults.standard.data(forKey: Self.catalogKey) {
            catalog = try? JSONDecoder().decode(MapCatalog.self, from: d)
        }
        openInstalled()
    }

    /// Abre los mapas descargados (se leen del archivo cuando hace falta: abrirlos cuesta poco).
    private func openInstalled() {
        let maps: [(id: String, map: OSMMapData)] = installed.compactMap { i in
            OSMMapData(url: Self.path(i.id)).map { (i.id, $0) }
        }
        OSMMapData.setCountries(maps)
        activeID = OSMMapData.currentID
    }

    private func saveInstalled() {
        if let d = try? JSONEncoder().encode(installed) { UserDefaults.standard.set(d, forKey: Self.installedKey) }
    }

    func isInstalled(_ id: String) -> Bool { installed.contains { $0.id == id } }

    /// Hay una versión más nueva en el catálogo que la descargada.
    func updateAvailable(_ i: Installed) -> Bool {
        guard let c = catalog?.paises.first(where: { $0.id == i.id }) else { return false }
        return c.variant(light: i.light).sha256 != i.sha256
    }

    // MARK: - Catálogo

    func refresh() {
        guard !checking else { return }
        checking = true
        var request = URLRequest(url: Self.catalogURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("MotoLink", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: request) { [weak self] data, response, _ in
            let ok = (response as? HTTPURLResponse).map { (200..<300).contains($0.statusCode) } ?? false
            let parsed = ok ? data.flatMap { try? JSONDecoder().decode(MapCatalog.self, from: $0) } : nil
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.checking = false
                guard let cat = parsed, let raw = data else {
                    self.errors["catalogo"] = "No se pudo cargar la lista de mapas (¿sin internet?)"
                    return
                }
                self.errors["catalogo"] = nil
                self.catalog = cat
                UserDefaults.standard.set(raw, forKey: Self.catalogKey)
                logLine("[MAPAS] catálogo: \(cat.paises.count) países")
            }
        }.resume()
    }

    // MARK: - Descargar y borrar

    func download(_ c: MapCountry) {
        guard progress[c.id] == nil else { return }
        let light = self.light
        errors[c.id] = nil
        progress[c.id] = 0
        let s = session ?? URLSession(configuration: .default, delegate: self, delegateQueue: .main)
        session = s
        let task = s.downloadTask(with: Self.fileURL(c, light: light))
        tasks[task.taskIdentifier] = (c, light)
        task.resume()
        logLine("[MAPAS] descargando \(c.nombre)\(light ? " (ligero)" : "")")
    }

    func delete(_ id: String) {
        installed.removeAll { $0.id == id }
        saveInstalled()
        openInstalled()
        try? FileManager.default.removeItem(at: Self.path(id))
        logLine("[MAPAS] borrado \(id)")
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        guard let job = tasks[downloadTask.taskIdentifier] else { return }
        let total = totalBytesExpectedToWrite > 0 ? Double(totalBytesExpectedToWrite) : Double(job.country.variant(light: job.light).bytes)
        progress[job.country.id] = min(0.99, Double(totalBytesWritten) / max(1, total))
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let job = tasks[downloadTask.taskIdentifier] else { return }
        let status = (downloadTask.response as? HTTPURLResponse)?.statusCode ?? 0
        let staging = FileManager.default.temporaryDirectory.appendingPathComponent("pais-\(job.country.id).cfmap")
        try? FileManager.default.removeItem(at: staging)
        guard (200..<300).contains(status), (try? FileManager.default.moveItem(at: location, to: staging)) != nil else {
            fail(job.country.id, "La descarga falló (\(status))")
            return
        }
        let expected = job.country.variant(light: job.light)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let error = Self.install(staging, id: job.country.id, expected: expected.sha256)
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let error = error {
                    self.fail(job.country.id, error)
                    return
                }
                self.progress[job.country.id] = nil
                self.installed.removeAll { $0.id == job.country.id }
                self.installed.append(Installed(id: job.country.id, sha256: expected.sha256, bytes: expected.bytes,
                                                light: job.light, fecha: job.country.fecha))
                self.saveInstalled()
                self.openInstalled()
                if self.suggestion?.id == job.country.id { self.suggestion = nil }
                logLine("[MAPAS] \(job.country.nombre) listo (\(expected.sha256.prefix(8)))")
            }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let job = tasks.removeValue(forKey: task.taskIdentifier) else { return }
        if let error = error, progress[job.country.id] != nil {
            fail(job.country.id, "La descarga se cortó: \(error.localizedDescription)")
        }
    }

    private func fail(_ id: String, _ message: String) {
        progress[id] = nil
        errors[id] = message
        logLine("[MAPAS] \(id): \(message)")
    }

    /// Revisa la huella y que el mapa se pueda leer; después lo pone en su lugar.
    static func install(_ file: URL, id: String, expected: String) -> String? {
        guard let sha = MapUpdater.sha256(of: file), sha == expected else { return "La huella del archivo no coincide" }
        guard let map = OSMMapData(url: file), map.version >= 2, map.tileCount > 0 else { return "El archivo no es un mapa válido" }
        _ = map
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let dest = path(id)
            try? FileManager.default.removeItem(at: dest)
            try FileManager.default.moveItem(at: file, to: dest)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var d = dest
            try? d.setResourceValues(values)
            return nil
        } catch {
            return "No se pudo guardar: \(error.localizedDescription)"
        }
    }

    // MARK: - El país donde estás

    /// Con cada posición (como mucho cada 5 s): elige el mapa del lugar y, si estás en un país del
    /// catálogo sin su mapa, lo ofrece (una vez; «Ahora no» lo calla 7 días).
    func located(_ g: GeoPoint) {
        guard Date().timeIntervalSince(lastChoice) > 5 else { return }
        lastChoice = Date()
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let changed = OSMMapData.choose(for: g)
            let id = OSMMapData.currentID
            let covered = OSMMapData.current?.covers(g) ?? false
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let c = changed { logLine("[MAPAS] mapa en uso: \(c)") }
                self.activeID = id
                guard !covered, self.suggestion == nil, let cat = self.catalog,
                      let country = cat.country(lat: g.lat, lon: g.lon), !self.isInstalled(country.id),
                      !self.snoozed(country.id) else { return }
                self.suggestion = country
            }
        }
    }

    private func snoozed(_ id: String) -> Bool {
        let until = (UserDefaults.standard.dictionary(forKey: Self.snoozeKey) as? [String: Double])?[id] ?? 0
        return Date().timeIntervalSince1970 < until
    }

    func notNow(_ id: String) {
        var d = (UserDefaults.standard.dictionary(forKey: Self.snoozeKey) as? [String: Double]) ?? [:]
        d[id] = Date().addingTimeInterval(7 * 24 * 3600).timeIntervalSince1970
        UserDefaults.standard.set(d, forKey: Self.snoozeKey)
        suggestion = nil
    }

    static func size(_ bytes: Int) -> String {
        let mb = Double(bytes) / 1_000_000
        return mb >= 10 ? "\(Int(mb.rounded())) MB" : String(format: "%.1f MB", mb)
    }
}
