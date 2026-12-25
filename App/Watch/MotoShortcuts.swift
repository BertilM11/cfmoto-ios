// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.15: «Oye Siri, conecta MotoLink» y el atajo en la app Atajos.
import AppIntents

@available(iOS 16.0, *)
struct MotoShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ConnectBikeIntent(),
            phrases: [
                "Conecta \(.applicationName)",
                "Conectar \(.applicationName) a la moto",
                "Conecta la moto con \(.applicationName)",
            ],
            shortTitle: "Conectar a la moto",
            systemImageName: "bolt.horizontal.fill"
        )
    }
}
