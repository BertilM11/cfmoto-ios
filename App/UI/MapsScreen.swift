// SPDX-License-Identifier: AGPL-3.0-or-later
import SwiftUI

/// 0.9.11: «Mapas». Guatemala viene con la app; los demás países se bajan uno a uno, solo si
/// la persona los pide. Se arman con la misma herramienta y el mismo estilo que el de Guatemala.
struct MapsScreen: View {
    @ObservedObject private var library = MapLibrary.shared
    @State private var openRegions: Set<String> = ["Centroamérica"]
    @State private var confirmDelete: String?
    /// 0.9.12: buscar un estado o provincia en las regiones largas.
    @State private var filters: [String: String] = [:]

    var body: some View {
        DarkPage(title: "Mapas") {
            Text("Descarga solo el mapa de tu país. Funcionan sin internet: mapa, búsqueda y rutas.")
                .font(.subheadline).foregroundColor(Brand.dim)

            section("INCLUIDO EN LA APP")
            Card {
                HStack(spacing: 12) {
                    Text("🇬🇹").font(.system(size: 30))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Guatemala").font(.headline)
                        Text("Viene con MotoLink").font(.footnote).foregroundColor(Brand.dim)
                    }
                    Spacer()
                    if library.activeID == "guatemala" { badge("En uso", .green) }
                }
            }

            if !library.installed.isEmpty {
                section("TUS MAPAS")
                Text(spaceLine).font(.caption).foregroundColor(Brand.dim)
                if library.updates.count > 1 {
                    Button {
                        library.updateAll()
                    } label: {
                        Text("Actualizar todos (\(library.updates.count))").bold().frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).tint(Brand.blue)
                }
                ForEach(library.installed, id: \.id) { item in
                    installedCard(item)
                }
            }

            section("DESCARGAR")
            if let catalog = library.catalog {
                ForEach(catalog.regions, id: \.self) { region in
                    regionCard(region, catalog.countries(in: region, filter: filters[region] ?? "").filter { !library.isInstalled($0.id) },
                               searchable: catalog.countries(in: region).count > 10)
                }
                Text("Cerca de una frontera se dibujan y se usan para las rutas los dos países, si tienes los dos mapas. Los viajes largos se calculan solos por etapas (hasta unos 2000 km).")
                    .font(.caption).foregroundColor(Brand.dim)
            } else {
                Card {
                    if library.checking {
                        ProgressView("Cargando la lista de mapas…")
                    } else {
                        Text(library.errors["catalogo"] ?? "Toca para cargar la lista de mapas.").font(.footnote).foregroundColor(Brand.dim)
                        Button("Cargar la lista") { library.refresh() }
                    }
                }
            }

            Card {
                Toggle(isOn: $library.light) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mapa ligero (sin edificios)").font(.headline)
                        Text("Pesa casi la mitad. Las calles, la búsqueda y las rutas son iguales; solo no dibuja los edificios.")
                            .font(.caption).foregroundColor(Brand.dim)
                    }
                }
                .tint(Brand.blue)
            }
            Text("Mapas © OpenStreetMap (ODbL) · datos de Geofabrik").font(.caption2).foregroundColor(Brand.dim)
        }
        .onAppear { library.refresh() }
        .confirmationDialog("¿Borrar este mapa?", isPresented: Binding(get: { confirmDelete != nil }, set: { if !$0 { confirmDelete = nil } }),
                            titleVisibility: .visible) {
            Button("Borrar", role: .destructive) {
                if let id = confirmDelete { library.delete(id) }
                confirmDelete = nil
            }
            Button("Cancelar", role: .cancel) { confirmDelete = nil }
        } message: {
            Text("Se puede volver a descargar cuando quieras.")
        }
    }

    /// 0.9.13: cuánto ocupan los mapas y cuánto queda libre.
    private var spaceLine: String {
        let free = MapLibrary.freeBytes().map { " · quedan \(MapLibrary.size(Int($0))) libres en el iPhone" } ?? ""
        return "Ocupan \(MapLibrary.size(library.usedBytes))\(free)"
    }

    private func section(_ title: String) -> some View {
        Text(title).font(.caption.weight(.semibold)).foregroundColor(Brand.dim).padding(.top, 6)
    }

    private func badge(_ text: String, _ color: Color) -> some View {
        Text(text).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 4)
            .background(color, in: Capsule()).foregroundColor(color == .orange ? .black : .white)
    }

    private func country(_ id: String) -> MapCountry? { library.catalog?.paises.first { $0.id == id } }

    @ViewBuilder
    private func installedCard(_ item: MapLibrary.Installed) -> some View {
        let c = country(item.id)
        Card {
            HStack(spacing: 12) {
                Text(c?.flag ?? "🗺️").font(.system(size: 30))
                VStack(alignment: .leading, spacing: 2) {
                    Text(c?.nombre ?? item.id).font(.headline)
                    Text("\(MapLibrary.size(item.bytes))\(item.light ? " · ligero" : "")\(item.fecha.map { " · datos del \(Self.day($0))" } ?? "")")
                        .font(.footnote).foregroundColor(Brand.dim)
                }
                Spacer()
                if library.activeID == item.id {
                    badge("En uso", .green)
                } else if library.updateAvailable(item) {
                    badge("Nueva versión", .orange)
                }
            }
            if let p = library.progress[item.id] {
                ProgressView(value: p) { Text("Descargando… \(Int(p * 100)) %").font(.caption) }.tint(Brand.blue)
            } else {
                HStack {
                    if library.updateAvailable(item), let c = c {
                        Button {
                            library.download(c)
                        } label: {
                            Text("Actualizar (\(MapLibrary.size(c.variant(light: library.light).bytes)))").bold().frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).tint(Brand.blue)
                    }
                    Button(role: .destructive) {
                        confirmDelete = item.id
                    } label: {
                        Text("Borrar").bold().frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
            if let e = library.errors[item.id] { Text(e).font(.caption).foregroundColor(.orange) }
        }
    }

    private func regionCard(_ region: String, _ countries: [MapCountry], searchable: Bool) -> some View {
        Card {
            Button {
                if openRegions.contains(region) { openRegions.remove(region) } else { openRegions.insert(region) }
            } label: {
                HStack {
                    Text(region).font(.headline)
                    Spacer()
                    Image(systemName: openRegions.contains(region) ? "chevron.up" : "chevron.down").foregroundColor(Brand.dim)
                }
            }
            .buttonStyle(.plain)
            if openRegions.contains(region) {
                if searchable {
                    TextField(region == "Canadá" ? "Buscar provincia" : "Buscar estado o región",
                              text: Binding(get: { filters[region] ?? "" }, set: { filters[region] = $0 }))
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                }
                if countries.isEmpty {
                    Text((filters[region] ?? "").isEmpty ? "Ya tienes todos los mapas de esta región." : "Ninguno coincide.")
                        .font(.footnote).foregroundColor(Brand.dim)
                }
                ForEach(countries) { c in
                    Divider().overlay(Color.white.opacity(0.08))
                    HStack(spacing: 12) {
                        Text(c.flag).font(.system(size: 28))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(c.nombre).font(.body.weight(.semibold))
                            let bytes = c.variant(light: library.light).bytes
                            if MapLibrary.fits(bytes, free: MapLibrary.freeBytes()) {
                                Text(MapLibrary.size(bytes)).font(.caption).foregroundColor(Brand.dim)
                            } else {
                                Text("\(MapLibrary.size(bytes)) · no cabe en el iPhone").font(.caption).foregroundColor(.orange)
                            }
                        }
                        Spacer()
                        if let p = library.progress[c.id] {
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Descargando… \(Int(p * 100)) %").font(.caption.bold()).foregroundColor(Brand.blue)
                                ProgressView(value: p).tint(Brand.blue).frame(width: 120)
                            }
                        } else {
                            Button {
                                library.download(c)
                            } label: {
                                Image(systemName: "arrow.down.circle.fill").font(.system(size: 30)).foregroundColor(Brand.blue)
                            }
                            .accessibilityLabel("Descargar \(c.nombre)")
                        }
                    }
                    if let e = library.errors[c.id] { Text(e).font(.caption).foregroundColor(.orange) }
                }
            }
        }
    }

    static func day(_ iso: String) -> String {
        let f = ISO8601DateFormatter()
        guard let d = f.date(from: iso) else { return String(iso.prefix(10)) }
        let out = DateFormatter()
        out.locale = Locale(identifier: "es")
        out.dateFormat = "d MMM yyyy"
        return out.string(from: d)
    }
}

/// 0.9.11: «Estás en …»: ofrece el mapa del país donde estás. Solo se baja si la persona lo pide.
struct MapSuggestionSheet: View {
    let country: MapCountry
    @ObservedObject private var library = MapLibrary.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Text(country.flag).font(.system(size: 44))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Estás en \(country.nombre)").font(.title3.bold())
                    Text("No tienes su mapa todavía.").font(.subheadline).foregroundColor(Brand.dim)
                }
            }
            Text("Con su mapa (\(MapLibrary.size(country.variant(light: library.light).bytes))) tendrás calles, búsqueda y rutas sin internet. Hasta entonces se sigue con lo que ya tienes.")
                .font(.subheadline)
            if let p = library.progress[country.id] {
                ProgressView(value: p) { Text("Descargando… \(Int(p * 100)) %") }.tint(Brand.blue)
            } else {
                Button {
                    library.download(country)
                } label: {
                    Text("Descargar \(country.nombre) (\(MapLibrary.size(country.variant(light: library.light).bytes)))")
                        .bold().frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent).tint(Brand.blue)
            }
            Button("Ahora no") {
                library.notNow(country.id)
                dismiss()
            }
            .frame(maxWidth: .infinity)
            Text("Solo se descarga si tú lo pides.").font(.caption).foregroundColor(Brand.dim).frame(maxWidth: .infinity)
        }
        .padding(24)
        .presentationDetents([.medium])
        .background(Brand.bg.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
    }
}
