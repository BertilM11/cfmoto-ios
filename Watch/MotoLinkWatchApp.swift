// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.14: MotoLink para Apple Watch. Un control remoto del iPhone: conectar o detener el envío
// a la moto, la música y los destinos guardados (con el próximo giro mientras guía).
import SwiftUI

@main
struct MotoLinkWatchApp: App {
    @StateObject private var model = WatchModel.shared

    var body: some Scene {
        WindowGroup {
            TabView(selection: $model.page) {
                MotoPage().tag(0)
                MusicPage().tag(1)
                PlacesPage().tag(2)
            }
            .tabViewStyle(.verticalPage)
            .environmentObject(model)
        }
    }
}

enum WatchBrand {
    static let blue = Color(red: 0.12, green: 0.48, blue: 1.0)
    static let green = Color(red: 0.13, green: 0.77, blue: 0.43)
    static let amber = Color(red: 1.0, green: 0.69, blue: 0.13)
}

/// Página 1: la moto (y el próximo giro si hay una ruta).
struct MotoPage: View {
    @EnvironmentObject var model: WatchModel

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    Circle().fill(model.sending ? WatchBrand.green : model.linked ? WatchBrand.amber : .gray).frame(width: 10, height: 10)
                    Text(model.linked ? model.status : "Moto sin conectar")
                        .font(.footnote.weight(.semibold))
                        .lineLimit(2)
                    Spacer(minLength: 0)
                }
                if model.navActive {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Image(systemName: WatchManeuver.symbol(model.navKind))
                                .font(.title2.weight(.bold))
                                .foregroundStyle(WatchBrand.blue)
                            Text(model.navDistance).font(.title3.weight(.bold))
                        }
                        Text(model.navText).font(.footnote).lineLimit(2)
                        Text("Llegada \(model.navArrival)").font(.caption2).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }
                if model.linked {
                    Button(role: .destructive) { model.send(.disconnect) } label: {
                        Label("Detener", systemImage: "stop.fill").frame(maxWidth: .infinity)
                    }
                } else {
                    Button { model.send(.connect) } label: {
                        Label("Conectar a la moto", systemImage: "bolt.horizontal.fill").frame(maxWidth: .infinity)
                    }
                    .tint(WatchBrand.blue)
                }
                if model.navActive {
                    Button { model.send(.stopRoute) } label: { Label("Terminar ruta", systemImage: "xmark") }
                }
                if !model.note.isEmpty {
                    Text(model.note).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
            }
        }
        .navigationTitle("MotoLink")
    }
}

/// Página 2: la música del iPhone (Apple Music o Spotify, la que elegiste en MotoLink).
struct MusicPage: View {
    @EnvironmentObject var model: WatchModel

    var body: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 0)
            Text(model.musicTitle.isEmpty ? "Sin música" : model.musicTitle)
                .font(.headline).lineLimit(2).multilineTextAlignment(.center)
            Text(model.musicTitle.isEmpty ? "Reproduce algo en el iPhone" : model.musicArtist)
                .font(.footnote).foregroundStyle(.secondary).lineLimit(1)
            HStack(spacing: 10) {
                Button { model.send(.previous) } label: { Image(systemName: "backward.fill") }
                Button { model.send(.playPause) } label: { Image(systemName: model.musicPlaying ? "pause.fill" : "play.fill").font(.title2) }
                    .tint(WatchBrand.blue)
                Button { model.send(.next) } label: { Image(systemName: "forward.fill") }
            }
            if !model.musicSource.isEmpty {
                Text(model.musicSource).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .navigationTitle("Música")
    }
}

/// Página 3: Casa, Trabajo, favoritos y recientes. Tocar uno inicia la ruta en el iPhone.
struct PlacesPage: View {
    @EnvironmentObject var model: WatchModel
    @State private var chosen: WatchPlace?

    var body: some View {
        List {
            if model.places.isEmpty && model.recent.isEmpty {
                Text("Guarda Casa, Trabajo o favoritos en el mapa de MotoLink en el iPhone.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if !model.places.isEmpty {
                Section("Guardados") {
                    ForEach(model.places) { p in row(p) }
                }
            }
            if !model.recent.isEmpty {
                Section("Recientes") {
                    ForEach(model.recent) { p in row(p) }
                }
            }
        }
        .navigationTitle("Destinos")
        .onChange(of: model.demoChosen) { _, p in chosen = p }
        .confirmationDialog(chosen.map { "¿Ir a \($0.name)?" } ?? "", isPresented: Binding(get: { chosen != nil }, set: { if !$0 { chosen = nil } }), titleVisibility: .visible) {
            Button("Iniciar ruta") {
                if let p = chosen { model.go(p) }
                chosen = nil
            }
            Button("Cancelar", role: .cancel) { chosen = nil }
        }
    }

    private func row(_ p: WatchPlace) -> some View {
        Button { chosen = p } label: {
            Label(p.name, systemImage: p.symbol).lineLimit(2)
        }
    }
}
