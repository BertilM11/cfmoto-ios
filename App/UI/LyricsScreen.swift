// SPDX-License-Identifier: AGPL-3.0-or-later
//
// 0.9.8: la letra en el iPhone, al estilo de Apple Music (referencia visual: Apple Music-like
// Lyrics, AMLL, AGPL-3.0; aquí hecho con SwiftUI). Usa la misma letra que la moto (LRCLIB): la
// línea que suena en blanco y las demás más tenues y desenfocadas; la portada de fondo, muy
// desenfocada y en movimiento lento.
import SwiftUI
import UIKit

/// Lo que muestra la pantalla de la letra, leído del estado del tablero 10 veces por segundo
/// (solo se publica lo que cambia).
final class LyricsFeed: ObservableObject {
    @Published private(set) var title = ""
    @Published private(set) var artist = ""
    @Published private(set) var artwork: UIImage?
    @Published private(set) var lines: [LyricLine] = []
    @Published private(set) var estimated = false
    @Published private(set) var index = -1
    @Published private(set) var status: LyricsStatus = .idle
    @Published private(set) var playing = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var lyricsOn = false
    @Published private(set) var available = false
    private var timer: Timer?
    private var artKey = ""

    func start() {
        stop()
        tick()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let st = DashState.shared.musicAndLyrics()
        let m = st.music
        if available != m.available { available = m.available }
        if title != m.title { title = m.title }
        if artist != m.artist { artist = m.artist }
        let key = LyricsSnapshot.key(m)
        if key != artKey || (artwork == nil && m.artwork != nil) {
            artKey = key
            artwork = m.artwork.map { UIImage(cgImage: $0) }
        }
        var pos = m.position
        if m.playing { pos += max(0, Date().timeIntervalSinceReferenceDate - m.positionTime) }
        let p = m.duration > 0 ? max(0, min(1, pos / m.duration)) : 0
        if abs(p - progress) > 0.002 { progress = p }
        if playing != m.playing { playing = m.playing }
        if lyricsOn != st.on { lyricsOn = st.on }
        if status != st.status { status = st.status }
        if let l = st.lyrics, l.key == key, m.available, l.timed {
            if lines != l.lines { lines = l.lines }
            if estimated != l.estimated { estimated = l.estimated }
            let i = l.index(at: pos) ?? -1
            if i != index { index = i }
        } else {
            if !lines.isEmpty { lines = [] }
            if index != -1 { index = -1 }
        }
    }
}

struct LyricsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var feed = LyricsFeed()
    @ObservedObject private var store = DashStore.shared
    @ObservedObject private var spotify = SpotifyService.shared
    @ObservedObject private var spotifyWeb = SpotifyWeb.shared
    @State private var drift = false

    private var useSpotify: Bool { store.config.musicProvider == .spotify }

    var body: some View {
        ZStack {
            background
            VStack(alignment: .leading, spacing: 0) {
                header
                lyrics
                footer
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { feed.start() }
        .onDisappear { feed.stop() }
    }

    // MARK: Fondo

    private var background: some View {
        GeometryReader { g in
            ZStack {
                Color(red: 0.06, green: 0.06, blue: 0.09)
                if let art = feed.artwork {
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: g.size.width * 1.9, height: g.size.height * 1.3)
                        .rotationEffect(.degrees(drift ? 22 : -22))
                        .blur(radius: 70)
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: g.size.width * 1.4, height: g.size.width * 1.4)
                        .rotationEffect(.degrees(drift ? -38 : 38))
                        .offset(x: drift ? 70 : -70, y: drift ? -90 : 130)
                        .blur(radius: 60)
                        .opacity(0.55)
                } else {
                    LinearGradient(colors: [Color(red: 0.16, green: 0.2, blue: 0.32), Color(red: 0.05, green: 0.06, blue: 0.1)],
                                   startPoint: .top, endPoint: .bottom)
                }
                Color.black.opacity(0.32)
            }
            .frame(width: g.size.width, height: g.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 26).repeatForever(autoreverses: true)) { drift = true }
        }
    }

    // MARK: Cabecera

    private var header: some View {
        HStack(spacing: 14) {
            Group {
                if let art = feed.artwork {
                    Image(uiImage: art).resizable().scaledToFill()
                } else {
                    RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.12))
                        .overlay(Image(systemName: "music.note").foregroundColor(.white.opacity(0.6)))
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 3) {
                Text(feed.title.isEmpty ? "Sin música" : feed.title)
                    .font(.system(size: 17, weight: .bold))
                    .lineLimit(1)
                Text(feed.artist)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Button { dismiss() } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.14), in: Circle())
            }
            .accessibilityLabel("Cerrar")
        }
        .foregroundColor(.white)
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    // MARK: Letra

    private var lyrics: some View {
        Group {
            if !feed.lyricsOn {
                message("La letra está apagada", "Enciéndela en Música › Letra.")
            } else if !feed.available {
                message("No hay nada sonando", "Pon música y la letra aparece aquí.")
            } else if feed.lines.isEmpty {
                switch feed.status {
                case .searching: message("Buscando la letra…", "En LRCLIB.")
                case .missing: message("Esta canción no tiene letra en LRCLIB", "Si alguien la sube, aparece con «Buscar letras de nuevo» o sola en 24 h.")
                case .idle: message("Sin letra por ahora", "Hace falta internet para buscarla.")
                }
            } else {
                flow
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var flow: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    Color.clear.frame(height: 110)
                    ForEach(Array(feed.lines.enumerated()), id: \.offset) { i, line in
                        let d = feed.index < 0 ? i + 1 : abs(i - feed.index)
                        Text(line.text)
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                            .opacity(d == 0 ? 1 : max(0.22, 0.55 - 0.1 * Double(d - 1)))
                            .blur(radius: d == 0 ? 0 : min(3.5, 0.9 + 0.8 * Double(d - 1)))
                            .scaleEffect(d == 0 ? 1 : 0.96, anchor: .leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id(i)
                            .animation(.easeOut(duration: 0.35), value: feed.index)
                    }
                    Color.clear.frame(height: 380)
                }
                .padding(.horizontal, 24)
            }
            .onChange(of: feed.index) { i in
                withAnimation(.easeOut(duration: 0.45)) { proxy.scrollTo(max(0, i), anchor: UnitPoint(x: 0, y: 0.3)) }
            }
            .onAppear {
                DispatchQueue.main.async { proxy.scrollTo(max(0, feed.index), anchor: UnitPoint(x: 0, y: 0.3)) }
            }
        }
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.08),
                                     .init(color: .black, location: 0.86), .init(color: .clear, location: 1)],
                             startPoint: .top, endPoint: .bottom))
    }

    private func message(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.system(size: 28, weight: .bold)).foregroundColor(.white.opacity(0.85))
            Text(detail).font(.system(size: 15)).foregroundColor(.white.opacity(0.6))
            if feed.status == .missing && feed.lyricsOn {
                Button("Buscar letras de nuevo") { LyricsService.shared.searchAgain() }
                    .buttonStyle(.bordered)
                    .tint(.white)
                    .padding(.top, 6)
            }
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    // MARK: Controles

    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(feed.estimated ? "Letra aproximada (sin sincronizar) · LRCLIB" : "Letra: LRCLIB")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.45))
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.25))
                    Capsule().fill(Color.white).frame(width: max(5, g.size.width * feed.progress))
                }
            }
            .frame(height: 5)
            HStack(spacing: 56) {
                Button { useSpotify ? spotify.previous() : MusicService.shared.previous() } label: {
                    Image(systemName: "backward.fill")
                }
                Button { useSpotify ? spotify.toggle() : MusicService.shared.toggle() } label: {
                    Image(systemName: feed.playing ? "pause.fill" : "play.fill").font(.system(size: 40))
                }
                Button { useSpotify ? spotify.next() : MusicService.shared.next() } label: {
                    Image(systemName: "forward.fill")
                }
            }
            .font(.system(size: 28))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .disabled(useSpotify ? !(spotify.connected || spotifyWeb.signedIn) : !MusicService.supported)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 22)
    }
}

/// 0.9.10: «Buscar letras de nuevo» como botón de verdad, con lo que encontró debajo.
struct LyricsSearchButton: View {
    @ObservedObject private var service = LyricsService.shared
    @ObservedObject private var store = DashStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                service.searchAgain()
            } label: {
                HStack(spacing: 8) {
                    if service.manual == .searching {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text("Buscar letras de nuevo")
                }
                .font(.body.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .tint(Brand.blue)
            .disabled(!store.config.lyricsWanted || service.manual == .searching)
            if let text = service.manual.message {
                Text(text).font(.caption).foregroundColor(Brand.dim)
            }
        }
    }
}
