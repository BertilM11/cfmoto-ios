// SPDX-License-Identifier: AGPL-3.0-or-later
import Foundation

/// 0.9.10: datos del código QR que muestra la moto en «Conéctese con el teléfono móvil».
///
/// La pantalla de la CFMOTO muestra un enlace (de Carbit, quien hace la conexión del teléfono con
/// la pantalla) que trae la red Wi-Fi Direct de la moto y su clave. MotoLink solo lo lee: no
/// cambia nada en la moto. También acepta el formato estándar «WIFI:S:…;P:…;;».
struct BikeQR: Equatable {
    /// Nombre de la red Wi-Fi de la moto (DIRECT-…).
    var ssid: String
    /// Clave de esa red.
    var password: String
    /// Nombre corto que muestra la moto (p. ej. «CFMOTO-173103»), si viene.
    var name: String?

    static func parse(_ text: String) -> BikeQR? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.uppercased().hasPrefix("WIFI:") { return wifi(String(t.dropFirst(5))) }
        guard let c = URLComponents(string: t), let items = c.queryItems else { return nil }
        func value(_ k: String) -> String? {
            items.first { $0.name.lowercased() == k }?.value?.trimmingCharacters(in: .whitespaces)
        }
        guard let ssid = value("ssid"), !ssid.isEmpty, let pwd = value("pwd") ?? value("password"), !pwd.isEmpty else { return nil }
        let name = value("name").flatMap { $0.isEmpty ? nil : $0 }
        return BikeQR(ssid: ssid, password: pwd, name: name)
    }

    /// Formato estándar de los QR de Wi-Fi: campos «X:valor;» con «\» para escapar.
    private static func wifi(_ body: String) -> BikeQR? {
        var fields: [String: String] = [:]
        var key = ""
        var value = ""
        var inValue = false
        var escape = false
        for ch in body {
            if escape { value.append(ch); escape = false; continue }
            if inValue {
                if ch == "\\" { escape = true } else if ch == ";" {
                    fields[key.uppercased()] = value
                    key = ""; value = ""; inValue = false
                } else { value.append(ch) }
            } else if ch == ":" { inValue = true } else if ch != ";" { key.append(ch) }
        }
        guard let s = fields["S"], !s.isEmpty, let p = fields["P"], !p.isEmpty else { return nil }
        return BikeQR(ssid: s, password: p, name: nil)
    }
}
