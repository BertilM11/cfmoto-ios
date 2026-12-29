// SPDX-License-Identifier: AGPL-3.0-or-later
import Darwin
import MachO
import SwiftUI
import UIKit

// 0.9.17: si la app se cierra por un error, se guarda la causa para verla y compartirla la próxima
// vez. No se envía a ningún sitio: solo sale del iPhone si se comparte a mano.

// Preparados al abrir: dentro de una señal solo se puede escribir en un archivo ya abierto.
private var crashFD: Int32 = -1
private let crashFrames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 64)

private func crashWrite(_ s: StaticString) {
    _ = write(crashFD, s.utf8Start, s.utf8CodeUnitCount)
}

private func crashSignal(_ sig: Int32) {
    if crashFD >= 0 {
        switch sig {
        case SIGTRAP: crashWrite("señal SIGTRAP (error interno de Swift)\n")
        case SIGILL: crashWrite("señal SIGILL\n")
        case SIGABRT: crashWrite("señal SIGABRT\n")
        case SIGSEGV: crashWrite("señal SIGSEGV (memoria)\n")
        case SIGBUS: crashWrite("señal SIGBUS (memoria)\n")
        case SIGFPE: crashWrite("señal SIGFPE\n")
        default: crashWrite("otra señal\n")
        }
        backtrace_symbols_fd(crashFrames, backtrace(crashFrames, 64), crashFD)
    }
    // iOS sigue con su cierre normal (y su propio informe).
    signal(sig, SIG_DFL)
    raise(sig)
}

enum CrashReport {
    private static let headerKey = "caida-cabecera"
    private static var folder: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
    private static var current: URL { folder.appendingPathComponent("caida-en-curso.txt") }
    private static var last: URL { folder.appendingPathComponent("ultima-caida.txt") }

    /// Al abrir la app: rescata lo que dejó la vez anterior y se prepara para esta.
    static func install() {
        let defaults = UserDefaults.standard
        if let data = try? Data(contentsOf: current), !data.isEmpty {
            let header = defaults.string(forKey: headerKey) ?? ""
            try? (header + "\n" + String(decoding: data.prefix(20_000), as: UTF8.self)).write(to: last, atomically: true, encoding: .utf8)
        }
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        var system = utsname()
        uname(&system)
        let model = withUnsafeBytes(of: &system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        defaults.set("MotoLink iOS \(version) · \(model) · iOS \(UIDevice.current.systemVersion) · abierta \(Date()) · base 0x\(String(_dyld_get_image_vmaddr_slide(0), radix: 16))", forKey: headerKey)

        crashFD = open(current.path, O_WRONLY | O_CREAT | O_TRUNC, 0o600)
        guard crashFD >= 0 else { return }
        _ = backtrace(crashFrames, 64) // la primera llamada reserva memoria: mejor ahora que en la caída
        NSSetUncaughtExceptionHandler { e in
            let text = "\(e.name.rawValue): \(e.reason ?? "")\n" + e.callStackSymbols.joined(separator: "\n") + "\n"
            text.withCString { p in _ = write(crashFD, p, strlen(p)) }
        }
        for s in [SIGTRAP, SIGILL, SIGABRT, SIGSEGV, SIGBUS, SIGFPE] { signal(s, crashSignal) }
    }

    static func read() -> String? { try? String(contentsOf: last, encoding: .utf8) }
    static func clear() { try? FileManager.default.removeItem(at: last) }
}

/// Aviso en Inicio cuando la app se cerró por un error.
struct CrashCard: View {
    @State private var text = CrashReport.read()

    var body: some View {
        if let text = text {
            Card {
                Text("La app se cerró por un error la última vez").font(.headline).foregroundColor(.orange)
                Text("Comparte el detalle para poder corregirlo. No lleva la clave del Wi-Fi.")
                    .font(.footnote).foregroundColor(Brand.dim)
                ShareLink(item: text, subject: Text("Error de MotoLink")) {
                    Label("Compartir el error", systemImage: "square.and.arrow.up")
                        .font(.body.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.blue)
                Button("Quitar el aviso") {
                    CrashReport.clear()
                    self.text = nil
                }
                .font(.subheadline)
            }
        }
    }
}
