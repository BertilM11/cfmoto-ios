// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.15: acciones rápidas sin abrir el menú de la app. Este archivo lo comparten la app y la
// extensión de la Actividad en vivo:
//  - «Conectar a la moto» en el Centro de control, la pantalla bloqueada y Siri (abre MotoLink y
//    conecta).
//  - Botones «Detener» y «Terminar ruta» en la Actividad en vivo (también en el Smart Stack del
//    Apple Watch con watchOS 11). Se ejecutan dentro de la app.
// Nada del protocolo de la moto: solo llaman a lo que ya hace la app.
import Foundation
#if canImport(AppIntents)
import AppIntents
#endif

/// Lo que hace cada acción. Solo la app lo rellena (en la extensión queda vacío: allí no se ejecutan).
enum MotoActions {
    static var connect: (() -> Void)?
    static var disconnect: (() -> Void)?
    static var stopRoute: (() -> Void)?

    static func run(_ f: (() -> Void)?) async {
        await MainActor.run { f?() }
    }
}

#if canImport(AppIntents)
@available(iOS 16.0, *)
struct ConnectBikeIntent: AppIntent {
    static var title: LocalizedStringResource = "Conectar a la moto"
    static var description = IntentDescription("Abre MotoLink y empieza a enviar el panel a la moto.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await MotoActions.run(MotoActions.connect)
        return .result()
    }
}

#if canImport(ActivityKit)
@available(iOS 17.0, *)
struct DisconnectBikeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Detener el envío a la moto"

    func perform() async throws -> some IntentResult {
        await MotoActions.run(MotoActions.disconnect)
        return .result()
    }
}

@available(iOS 17.0, *)
struct StopRouteIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Terminar la ruta"

    func perform() async throws -> some IntentResult {
        await MotoActions.run(MotoActions.stopRoute)
        return .result()
    }
}
#endif
#endif
