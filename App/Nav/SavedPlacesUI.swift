// SPDX-License-Identifier: AGPL-3.0-or-later
import SwiftUI
import CoreLocation

/// 0.7.2: lo que aparece al tocar el buscador sin escribir nada: pegar una ubicación copiada,
/// los destinos guardados (Casa, Trabajo, favoritos) y los recientes.
struct SavedPlacesPanel: View {
    @ObservedObject private var places = SavedPlaces.shared
    let palette: Palette
    let onPaste: (String) -> Void
    let onGo: (SavedPlace) -> Void

    var body: some View {
        VStack(spacing: 0) {
            pasteRow
            let saved = places.ordered
            if !saved.isEmpty {
                header("Guardados")
                ForEach(saved) { place in
                    row(place, icon: place.kind.icon, detail: place.kind == .star ? nil : place.kind.title)
                        .contextMenu {
                            Button {
                                // 0.9.8: el cuadro lo muestra la pantalla de Navegación (esta lista se
                                // cierra al abrirlo y con ella se perdía qué lugar se renombraba).
                                PlaceRenamer.shared.ask(place)
                            } label: { Label("Cambiar nombre", systemImage: "pencil") }
                            Button(role: .destructive) {
                                places.remove(place)
                            } label: { Label("Quitar de guardados", systemImage: "trash") }
                        }
                }
            }
            let recent = places.recent.filter { places.savedMatch(lat: $0.lat, lon: $0.lon) == nil }
            if !recent.isEmpty {
                header("Recientes")
                ForEach(recent.prefix(5)) { place in
                    row(place, icon: "clock.arrow.circlepath", detail: nil)
                        .contextMenu {
                            ForEach(SavedPlace.Kind.allCases, id: \.self) { kind in
                                Button {
                                    let saved = places.save(name: kind == .star ? place.name : kind.title, lat: place.lat, lon: place.lon, kind: kind)
                                    // 0.9.8: al guardar en favoritos se pide el nombre de una vez.
                                    if kind == .star, let saved = saved { PlaceRenamer.shared.ask(saved) }
                                } label: { Label("Guardar como \(kind.title)", systemImage: kind.icon) }
                            }
                        }
                }
            }
            if saved.isEmpty && recent.isEmpty {
                Text("Para guardar un destino tocá ☆ al ver la ruta. También podés pegar coordenadas o un enlace de Google Maps, o mantener presionado un punto del mapa.")
                    .font(.system(size: 13))
                    .foregroundColor(palette.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
            } else {
                Text("Mantené presionado un destino para guardarlo o cambiarle el nombre.")
                    .font(.system(size: 11))
                    .foregroundColor(palette.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.top, 4)
                    .padding(.bottom, 9)
            }
        }
        .background(palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.20), radius: 12, y: 4)
    }

    /// El botón del sistema para pegar no muestra el aviso de «permitir pegar».
    private var pasteRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 20))
                .frame(width: 26)
                .foregroundColor(palette.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Pegar ubicación")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(palette.cardText)
                Text("Coordenadas o enlace de Google Maps, Waze…")
                    .font(.system(size: 13))
                    .foregroundColor(palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            PasteButton(payloadType: String.self) { strings in
                if let text = strings.first {
                    DispatchQueue.main.async { onPaste(text) }
                }
            }
            .labelStyle(.iconOnly)
            .buttonBorderShape(.capsule)
            .tint(palette.accent)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func header(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(palette.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .padding(.bottom, 2)
    }

    private func row(_ place: SavedPlace, icon: String, detail: String?) -> some View {
        Button {
            onGo(place)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .frame(width: 26)
                    .foregroundColor(palette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(place.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(palette.cardText)
                        .lineLimit(1)
                    if let detail = detail, detail != place.name {
                        Text(detail)
                            .font(.system(size: 13))
                            .foregroundColor(palette.secondaryText)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 0.7.2: la estrella de la tarjeta de la ruta: guarda el destino como Casa, Trabajo o
/// favorito, o lo quita si ya estaba guardado.
struct SaveDestinationButton: View {
    @ObservedObject var engine: NavEngine
    let palette: Palette
    @ObservedObject private var places = SavedPlaces.shared
    @State private var asking = false

    private var match: SavedPlace? {
        guard let c = engine.destinationCoordinate else { return nil }
        return places.savedMatch(lat: c.latitude, lon: c.longitude)
    }

    var body: some View {
        Button {
            asking = true
        } label: {
            Image(systemName: match == nil ? "star" : (match?.kind.icon ?? "star.fill"))
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(match == nil ? palette.secondaryText : palette.accent)
                .frame(width: 32, height: 32)
                .background(palette.field, in: Circle())
        }
        .disabled(engine.destinationCoordinate == nil)
        .accessibilityLabel(match == nil ? "Guardar destino" : "Destino guardado")
        .confirmationDialog(match == nil ? "Guardar «\(engine.destinationName)»" : "«\(match?.name ?? "")» está guardado",
                            isPresented: $asking, titleVisibility: .visible) {
            if let saved = match {
                Button("Quitar de guardados", role: .destructive) { places.remove(saved) }
            } else if let c = engine.destinationCoordinate {
                Button("Guardar como Casa") { places.save(name: "Casa", lat: c.latitude, lon: c.longitude, kind: .home) }
                Button("Guardar como Trabajo") { places.save(name: "Trabajo", lat: c.latitude, lon: c.longitude, kind: .work) }
                Button("Guardar en favoritos") {
                    if let saved = places.save(name: engine.destinationName, lat: c.latitude, lon: c.longitude, kind: .star) {
                        PlaceRenamer.shared.ask(saved)
                    }
                }
            }
            Button("Cancelar", role: .cancel) {}
        }
    }
}


/// 0.9.8: cambiar el nombre de un destino guardado. El cuadro va en la pantalla de Navegación
/// (que no se cierra), no en la lista de guardados: al abrirse el cuadro la lista se cerraba y se
/// perdía qué lugar se estaba renombrando, por eso «Guardar» no hacía nada.
final class PlaceRenamer: ObservableObject {
    static let shared = PlaceRenamer()
    @Published var showing = false
    @Published var name = ""
    /// El lugar que se renombra. Va aparte de `showing`: al pulsar «Guardar», SwiftUI puede cerrar
    /// el cuadro antes de llamar a la acción, y el lugar no se debe perder por eso.
    private var target: SavedPlace?

    func ask(_ place: SavedPlace) {
        target = place
        name = place.name
        // Un momento después: el menú o la ventana de «Guardar» que lo pidió se está cerrando.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self = self, self.target?.id == place.id else { return }
            self.showing = true
        }
    }

    func commit() {
        if let place = target { SavedPlaces.shared.rename(place, to: name) }
        target = nil
        showing = false
    }

    func cancel() {
        target = nil
        showing = false
    }
}

/// El cuadro «Cambiar nombre», para poner en una vista que siempre está.
struct PlaceRenameAlert: ViewModifier {
    @ObservedObject private var renamer = PlaceRenamer.shared

    func body(content: Content) -> some View {
        content.alert("Cambiar nombre", isPresented: $renamer.showing) {
            TextField("Nombre", text: $renamer.name)
            Button("Guardar") { renamer.commit() }
            Button("Cancelar", role: .cancel) { renamer.cancel() }
        } message: {
            Text("Así aparecerá en tus guardados y en la moto.")
        }
    }
}
