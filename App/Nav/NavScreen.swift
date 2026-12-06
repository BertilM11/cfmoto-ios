// SPDX-License-Identifier: AGPL-3.0-or-later
import SwiftUI
import MapKit

/// Pantalla principal: el mapa ocupa todo y encima van el buscador, las rutas y la guía.
struct NavScreen: View {
    @ObservedObject private var mapLibrary = MapLibrary.shared
    @ObservedObject private var engine = NavEngine.shared
    @ObservedObject private var location = LocationService.shared
    @StateObject private var search = PlaceSearch()
    @ObservedObject private var moto = LinkModel.shared
    @AppStorage("tema") private var themeRaw: String = AppTheme.system.rawValue
    @Environment(\.colorScheme) private var systemScheme
    @State private var following = true
    @State private var recenterToken = 0
    @State private var showMoto = false
    @State private var showPocket = false
    @ObservedObject private var requests = NavRequests.shared
    @State private var requestNote: String?
    @FocusState private var searchFocused: Bool

    private var theme: AppTheme {
        AppTheme(rawValue: themeRaw) ?? .system
    }

    private var palette: Palette {
        Palette.resolve(theme, system: systemScheme)
    }

    private var bottomInset: CGFloat {
        switch engine.phase {
        case .preview: return 250
        case .navigating: return 110
        case .arrived: return 110
        default: return 0
        }
    }

    var body: some View {
        let p = palette
        ZStack {
            NavMapView(
                engine: engine,
                palette: p,
                following: $following,
                recenterToken: recenterToken,
                bottomInset: bottomInset
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topArea(p)
                if !searchFocused {
                    HStack(alignment: .top) {
                        Spacer(minLength: 0)
                        floatingButtons(p)
                    }
                    .padding(.trailing, 12)
                    .padding(.top, 12)
                }
                Spacer(minLength: 0)
                bottomArea(p)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: engine.phase)
        .animation(.easeOut(duration: 0.2), value: searchFocused)
        .preferredColorScheme(theme == .system ? nil : p.scheme)
        // 0.9.8: «Cambiar nombre» de los guardados (aquí, porque esta pantalla no se cierra).
        .modifier(PlaceRenameAlert())
        // 0.9.11: en otro país sin su mapa, se ofrece (solo se baja si se pide).
        .sheet(item: Binding(get: { mapLibrary.suggestion }, set: { new in
            if new == nil, let id = mapLibrary.suggestion?.id { mapLibrary.notNow(id) }
        })) { country in
            MapSuggestionSheet(country: country)
        }
        .sheet(isPresented: $showMoto) {
            MotoPanel(model: moto)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showPocket) {
            PocketScreen()
        }
        .onAppear {
            location.activate()
            engine.hudStyle = p.hud
            if search.offline {
                // El índice de la búsqueda sin internet se arma en segundo plano desde ya.
                OSMSearchService.shared.warmUp()
            }
            if let mode = Demo.mode {
                runDemo(mode)
            }
        }
        .onChange(of: p.id) { _ in
            engine.hudStyle = palette.hud
        }
        .onChange(of: engine.phase) { phase in
            if phase == .navigating {
                following = true
                searchFocused = false
            }
            // 0.8.0: «Llévame a casa» de Siri: al tener la ruta, empieza la guía sola.
            if phase == .preview && requests.autoStart {
                requests.autoStart = false
                RouteManager.shared.start(engine)
            }
        }
        .onReceive(requests.$pending.compactMap { $0 }) { kind in
            requests.pending = nil
            handleRequest(kind)
        }
    }

    // MARK: - Zonas de la pantalla

    @ViewBuilder
    private func topArea(_ p: Palette) -> some View {
        switch engine.phase {
        case .navigating:
            VStack(spacing: 6) {
                ManeuverBanner(guidance: engine.guidance, simulated: engine.simulating, palette: p)
                MapCoverageChip(palette: p)
                if let rain = engine.guidance.rain {
                    // 0.8.1: lluvia pronosticada en la ruta (Open-Meteo).
                    Label(rain, systemImage: "cloud.rain.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(p.card, in: Capsule())
                        .foregroundColor(p.cardText)
                        .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            .transition(.move(edge: .top).combined(with: .opacity))
        case .arrived:
            EmptyView()
        default:
            VStack(spacing: 8) {
                SearchBar(search: search, palette: p, focused: $searchFocused, onSubmit: submitSearch)
                if searchFocused && !search.results.isEmpty {
                    SearchResults(results: search.results, palette: p, offline: search.offline,
                                  online: search.showingOnline, onPick: pick)
                } else if searchFocused && search.query.isEmpty {
                    // 0.7.2: pegar una ubicación, destinos guardados y recientes.
                    SavedPlacesPanel(palette: p, onPaste: { text in
                        search.query = text
                    }, onGo: { place in
                        go(place.coordinate, name: place.name)
                    })
                } else if !searchFocused && engine.phase == .idle {
                    // 0.8.0: Casa y Trabajo a un toque.
                    QuickDestinationChips(palette: p) { place in
                        NavRequests.shared.autoStart = false
                        go(place.coordinate, name: place.name)
                    }
                }
                if let note = requestNote {
                    Notice(text: note, palette: p)
                }
                if location.denied {
                    Notice(
                        text: "MotoLink necesita tu ubicación para navegar.",
                        palette: p,
                        actionTitle: "Ajustes",
                        action: openSettings
                    )
                }
                if let message = engine.message {
                    Notice(text: message, palette: p)
                }
                if engine.phase == .planning {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Calculando la ruta…")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(p.cardText)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(p.card, in: Capsule())
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
        }
    }

    @ViewBuilder
    private func bottomArea(_ p: Palette) -> some View {
        switch engine.phase {
        case .preview:
            RoutePreviewCard(
                engine: engine,
                palette: p,
                onStart: { RouteManager.shared.start(engine) },
                onSimulate: { engine.startSimulation() },
                onCancel: cancelPlan
            )
            .padding(.horizontal, 10)
            .padding(.bottom, 6)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        case .navigating:
            VStack(alignment: .leading, spacing: 8) {
                if engine.guidance.speedLimit > 0 {
                    // 0.8.1: velocidad máxima de la calle.
                    SpeedLimitBadge(kmh: engine.guidance.speedLimit,
                                    over: engine.guidance.speed * 3.6 > Double(engine.guidance.speedLimit) + 5)
                        .padding(.leading, 6)
                }
                TripBar(guidance: engine.guidance, palette: p, muted: $engine.voiceMuted, share: shareText(),
                        onEnd: { engine.cancel() })
            }
                .padding(.horizontal, 10)
                .padding(.bottom, 6)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .arrived:
            ArrivedCard(name: engine.destinationName, palette: p, onDone: { engine.cancel() })
                .padding(.horizontal, 10)
                .padding(.bottom, 6)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        default:
            ExternalGuideCard(palette: p)
                .padding(.horizontal, 10)
                .padding(.bottom, 6)
        }
    }

    private func floatingButtons(_ p: Palette) -> some View {
        VStack(spacing: 10) {
            Button {
                showMoto = true
            } label: {
                RoundIcon(
                    system: "antenna.radiowaves.left.and.right",
                    palette: p,
                    tint: moto.linked ? p.accent : nil,
                    badge: moto.linked ? Color(red: 0.14, green: 0.76, blue: 0.43) : nil
                )
            }
            Menu {
                Picker("Tema", selection: $themeRaw) {
                    ForEach(AppTheme.allCases, id: \.rawValue) { option in
                        Label(option.title, systemImage: option.icon).tag(option.rawValue)
                    }
                }
            } label: {
                RoundIcon(system: theme.icon, palette: p)
            }
            if engine.phase == .navigating {
                // Pantalla negra: la app sigue al frente y el mapa de la moto sigue al día.
                Button {
                    showPocket = true
                } label: {
                    RoundIcon(system: "moon.zzz.fill", palette: p)
                }
                .accessibilityLabel("Pantalla negra")
            }
            Button {
                following = true
                recenterToken += 1
            } label: {
                RoundIcon(
                    system: following || engine.phase != .navigating ? "location.fill" : "location",
                    palette: p,
                    tint: p.accent
                )
            }
        }
    }

    // MARK: - Acciones

    private func pick(_ result: SearchItem) {
        switch result.kind {
        case .online(let text):
            // 0.7.2: buscar en internet en OpenStreetMap (el buscador sigue abierto).
            search.searchOnline(text)
            return
        case .note, .opening:
            return
        default:
            break
        }
        searchFocused = false
        if let coordinate = result.coordinate {
            // Ya trae coordenadas: mapa guardado, internet, destino guardado o pegado.
            go(coordinate, name: result.title)
            return
        }
        guard let completion = result.completion else { return }
        search.resolve(completion) { item in
            guard let item = item else { return }
            search.clear()
            noteUsed(item)
            engine.plan(to: item)
        }
    }

    /// 0.8.0: mensaje para compartir la llegada (WhatsApp u otra app, lo elige el usuario).
    private func shareText() -> String {
        let clock = HUDFormat.clock(engine.guidance.eta)
        var text = "Voy en camino a \(engine.destinationName). Llego como a las \(clock.time) \(clock.suffix) (faltan \(HUDFormat.duration(engine.guidance.remainingTime)))."
        if let c = LocationService.shared.last?.coordinate {
            text += String(format: " Voy por aquí: https://maps.google.com/?q=%.5f,%.5f", c.latitude, c.longitude)
        }
        return text
    }

    /// 0.8.0: destino pedido por Siri o Atajos.
    private func handleRequest(_ kind: SavedPlace.Kind) {
        guard let place = SavedPlaces.shared.ordered.first(where: { $0.kind == kind }) else {
            requests.autoStart = false
            requestNote = "Primero guardá tu \(kind.title): buscá el lugar, y en la tarjeta de la ruta tocá ☆."
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { requestNote = nil }
            return
        }
        if engine.phase == .navigating { engine.cancel() }
        logLine("[RUTA] pedido de Siri o Atajos: ir a \(kind.title)")
        go(place.coordinate, name: place.name)
    }

    /// Va a un punto con coordenadas y lo anota en los recientes.
    private func go(_ coordinate: CLLocationCoordinate2D, name: String) {
        searchFocused = false
        search.clear()
        SavedPlaces.shared.noteUsed(name: name, lat: coordinate.latitude, lon: coordinate.longitude)
        engine.plan(toCoordinate: coordinate, name: name)
    }

    private func noteUsed(_ item: MKMapItem) {
        let c = item.placemark.coordinate
        SavedPlaces.shared.noteUsed(name: item.name ?? "Destino", lat: c.latitude, lon: c.longitude)
    }

    private func submitSearch() {
        let text = search.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        // Coordenadas pegadas, o en el mapa guardado: la tecla «Buscar» elige el primer
        // resultado útil; si solo queda «Buscar en internet», busca en internet.
        let usable = search.results.first { $0.coordinate != nil || $0.completion != nil }
        if search.offline || PlaceInput.parse(text) != nil || usable?.coordinate != nil {
            if let first = usable {
                pick(first)
            } else if let online = search.results.first(where: { if case .online = $0.kind { return true }; return false }) {
                pick(online)
            }
            return
        }
        searchFocused = false
        search.resolve(text: text) { item in
            guard let item = item else { return }
            search.clear()
            noteUsed(item)
            engine.plan(to: item)
        }
    }

    private func cancelPlan() {
        engine.cancel()
        recenterToken += 1
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Demostración para las capturas automáticas

    private func runDemo(_ mode: String) {
        Demo.startDumping()
        switch mode {
        case "search":
            themeRaw = AppTheme.light.rawValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                search.query = "Oakland"
                searchFocused = true
            }
        case "guardados":
            // 0.7.2: el panel de destinos guardados y recientes.
            themeRaw = AppTheme.light.rawValue
            let places = SavedPlaces.shared
            places.save(name: "Casa", lat: 14.5862, lon: -90.5521, kind: .home)
            places.save(name: "Trabajo", lat: 14.6037, lon: -90.5093, kind: .work)
            places.save(name: "Taller de la moto", lat: 14.6202, lon: -90.5361, kind: .star)
            places.noteUsed(name: "Aeropuerto La Aurora", lat: 14.5833, lon: -90.5275)
            places.noteUsed(name: "Antigua Guatemala", lat: 14.5573, lon: -90.7333)
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                searchFocused = true
            }
        case "pegado":
            // 0.7.2: un enlace de Google Maps pegado en el buscador.
            themeRaw = AppTheme.light.rawValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                search.query = "Taller Moto Express\nhttps://www.google.com/maps/place/Taller+Moto+Express/@14.60,-90.51,17z/data=!3m1!4b1!4m6!3m5!1s0x0:0x0!8m2!3d14.6012!4d-90.5134"
                searchFocused = true
            }
        case "moto":
            themeRaw = AppTheme.light.rawValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showMoto = true
            }
        default:
            themeRaw = (mode == "night" ? AppTheme.night : mode == "dark" ? AppTheme.dark : AppTheme.light).rawValue
            Demo.when({ LocationService.shared.last != nil }) {
                engine.plan(toCoordinate: Demo.destination, name: "Aeropuerto La Aurora")
                if mode != "preview" {
                    Demo.when({ engine.phase == .preview }) {
                        engine.startSimulation(speed: 13, skipToFirstTurn: true)
                    }
                }
            }
        }
    }
}
