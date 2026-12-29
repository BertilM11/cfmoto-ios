// SPDX-License-Identifier: AGPL-3.0-or-later
import SwiftUI
import UIKit

@main
struct CFMotoLinkApp: App {
    init() {
        CrashReport.install()
        // La app está en español: así Apple Maps entrega las indicaciones en español aunque
        // el iPhone esté en otro idioma (la voz también es en español).
        UserDefaults.standard.set(["es-MX", "es"], forKey: "AppleLanguages")
        // La moto muestra la imagen entera y pone sus indicadores en su propia franja, debajo
        // (comprobado con foto de la TFT). Solo se deja una franja libre si el usuario lo pide.
        HUDRenderer.reservedBottom = UserDefaults.standard.bool(forKey: "franjaLibre") ? 0.22 : 0
        AppRuntime.install()
        Self.styleBars()
        // 0.9.15: lo que hacen «Conectar a la moto» (Centro de control, Siri) y los botones de la
        // Actividad en vivo.
        MotoActions.connect = { LinkModel.shared.connect() }
        MotoActions.disconnect = { LinkModel.shared.disconnect() }
        MotoActions.stopRoute = { NavEngine.shared.cancel() }
        // 0.9.14: el Apple Watch (control remoto) se atiende desde que abre la app.
        DispatchQueue.main.async { WatchBridge.shared.start() }
    }

    /// Barras oscuras en toda la app, sin depender de si el iPhone está en modo claro u oscuro.
    private static func styleBars() {
        let bg = UIColor(red: 0.02, green: 0.03, blue: 0.05, alpha: 1)
        let dim = UIColor(red: 0.6, green: 0.65, blue: 0.73, alpha: 1)
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = bg
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.foregroundColor: UIColor.white]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        let tabs = UITabBarAppearance()
        tabs.configureWithOpaqueBackground()
        tabs.backgroundColor = UIColor(red: 0.035, green: 0.05, blue: 0.08, alpha: 1)
        tabs.shadowColor = .clear
        for item in [tabs.stackedLayoutAppearance, tabs.inlineLayoutAppearance, tabs.compactInlineLayoutAppearance] {
            item.normal.iconColor = dim
            item.normal.titleTextAttributes = [.foregroundColor: dim]
        }
        UITabBar.appearance().standardAppearance = tabs
        UITabBar.appearance().scrollEdgeAppearance = tabs
        UITabBar.appearance().unselectedItemTintColor = dim
    }

    var body: some Scene {
        WindowGroup {
            RootTabs()
                .onOpenURL { url in SpotifyService.shared.handle(url) }
        }
    }
}

extension Notification.Name {
    static let cfmAppBecameActive = Notification.Name("cfmAppBecameActive")
}

/// Estado de la app (al frente, en segundo plano, bloqueado) para el registro de diagnóstico.
/// Es lo que permite saber qué pasó con el vídeo a la moto mientras el iPhone estaba bloqueado.
enum AppRuntime {
    private static let lock = NSLock()
    private static var foreground = true
    private static var locked = false
    private static var installed = false

    /// 0.9.5: el iPhone está bloqueado.
    static var isLocked: Bool {
        lock.lock()
        defer { lock.unlock() }
        return locked
    }

    static var description: String {
        lock.lock()
        defer { lock.unlock() }
        let base = foreground ? "al frente" : "segundo plano"
        return locked ? base + "+bloqueado" : base
    }

    private static func update(foreground f: Bool? = nil, locked l: Bool? = nil) {
        lock.lock()
        if let f = f { foreground = f }
        if let l = l { locked = l }
        lock.unlock()
    }

    static func install() {
        guard !installed else { return }
        installed = true
        let center = NotificationCenter.default
        center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { _ in
            update(foreground: false)
            H264Encoder.noteAppTransition()
            logLine("[APP] pasa a segundo plano")
            // 0.9.0: menos memoria en segundo plano (iOS cierra antes las apps que ocupan mucho).
            OSMMapData.current?.trimCache(keep: 64)
            OSMLabelCache.shared.trim()
        }
        center.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: .main) { _ in
            OSMMapData.current?.trimCache(keep: 24)
            OSMLabelCache.shared.trim()
            logLine("[APP] aviso de memoria de iOS: se soltaron cachés del mapa propio")
        }
        center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { _ in
            update(foreground: true)
            H264Encoder.noteAppTransition()
            logLine("[APP] vuelve al frente")
            center.post(name: .cfmAppBecameActive, object: nil)
        }
        center.addObserver(forName: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil, queue: .main) { _ in
            update(locked: true)
            logLine("[APP] iPhone bloqueado")
        }
        center.addObserver(forName: UIApplication.protectedDataDidBecomeAvailableNotification, object: nil, queue: .main) { _ in
            update(locked: false)
            logLine("[APP] iPhone desbloqueado")
        }
    }
}
