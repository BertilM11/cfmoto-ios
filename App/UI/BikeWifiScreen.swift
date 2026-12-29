// SPDX-License-Identifier: AGPL-3.0-or-later
import AVFoundation
import SwiftUI
import UIKit

/// 0.9.10: la clave del Wi-Fi de la moto, leída del código QR de su pantalla.
///
/// Se guarda solo en el Llavero de este iPhone (nunca en el código ni en el repositorio). La app
/// no se une sola a la red (eso necesita un permiso de Apple que no da una cuenta gratuita): la
/// muestra y la copia para pegarla en Ajustes › Wi-Fi.
final class BikeWifi: ObservableObject {
    static let shared = BikeWifi()
    private static let ssidKey = "bike-wifi-ssid"
    private static let passwordKey = "bike-wifi-password"
    private static let nameKey = "bike-wifi-name"

    @Published private(set) var saved: BikeQR?

    private init() {
        if let s = Keychain.read(BikeWifi.ssidKey), let p = Keychain.read(BikeWifi.passwordKey) {
            saved = BikeQR(ssid: s, password: p, name: Keychain.read(BikeWifi.nameKey))
        }
    }

    func store(_ qr: BikeQR) {
        Keychain.save(qr.ssid, for: BikeWifi.ssidKey)
        Keychain.save(qr.password, for: BikeWifi.passwordKey)
        if let n = qr.name { Keychain.save(n, for: BikeWifi.nameKey) } else { Keychain.delete(BikeWifi.nameKey) }
        saved = qr
        // Sin la clave en el registro de la app.
        logLine("[WIFI] red de la moto guardada desde su código QR (\(qr.name ?? "sin nombre"))")
    }

    func forget() {
        Keychain.delete(BikeWifi.ssidKey)
        Keychain.delete(BikeWifi.passwordKey)
        Keychain.delete(BikeWifi.nameKey)
        saved = nil
    }

    /// Copia la clave para pegarla en Ajustes; se borra sola del portapapeles en 5 minutos y no
    /// pasa a otros dispositivos.
    func copyPassword() {
        guard let p = saved?.password else { return }
        UIPasteboard.general.setItems([["public.utf8-plain-text": p]],
                                      options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(300)])
    }
}

struct BikeWifiScreen: View {
    @ObservedObject private var wifi = BikeWifi.shared
    @State private var scanning = false
    @State private var showPassword = false
    @State private var copied = false
    @State private var problem: String?

    var body: some View {
        DarkPage(title: "Wi-Fi de la moto") {
            Card {
                Text("1. En la moto, abre «Conéctese con el teléfono móvil» (el código QR).").font(.subheadline)
                Text("2. Escanéalo aquí: MotoLink saca el nombre de la red y su clave.").font(.subheadline)
                Text("3. En Ajustes › Wi-Fi, toca la red de la moto y pega la clave.").font(.subheadline)
                Button {
                    problem = nil
                    scanning = true
                } label: {
                    Label(wifi.saved == nil ? "Escanear QR de la moto" : "Escanear de nuevo", systemImage: "qrcode.viewfinder")
                        .font(.body.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.blue)
                if let problem = problem {
                    Text(problem).font(.caption).foregroundColor(.orange)
                }
            }

            if let qr = wifi.saved {
                Card {
                    Text("Red de la moto").font(.footnote).foregroundColor(Brand.dim)
                    Text(qr.ssid).font(.headline).textSelection(.enabled)
                    if let n = qr.name { Text(n).font(.footnote).foregroundColor(Brand.dim) }
                    Text("Clave").font(.footnote).foregroundColor(Brand.dim).padding(.top, 4)
                    HStack {
                        Text(showPassword ? qr.password : String(repeating: "•", count: qr.password.count))
                            .font(.system(size: 34, weight: .bold, design: .monospaced))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                        Spacer()
                        Button {
                            showPassword.toggle()
                        } label: {
                            Image(systemName: showPassword ? "eye.slash" : "eye").font(.title3)
                        }
                        .accessibilityLabel(showPassword ? "Ocultar la clave" : "Mostrar la clave")
                    }
                    Button {
                        wifi.copyPassword()
                        copied = true
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    } label: {
                        Label(copied ? "Clave copiada" : "Copiar la clave", systemImage: copied ? "checkmark" : "doc.on.doc")
                            .font(.body.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(copied ? .green : Brand.blue)
                    Text("Ahora ve a Ajustes › Wi-Fi, toca «\(qr.ssid)» y pega la clave. Se borra sola del portapapeles en 5 minutos.")
                        .font(.caption).foregroundColor(Brand.dim)
                }
                Card {
                    Text("La clave se guarda solo en el Llavero de este iPhone, para no escanear cada vez. Si la moto la cambia, vuelve a escanear.")
                        .font(.caption).foregroundColor(Brand.dim)
                    Button(role: .destructive) {
                        wifi.forget()
                        copied = false
                        showPassword = false
                    } label: {
                        Label("Borrar la clave guardada", systemImage: "trash")
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $scanning) {
            QRScannerSheet { text in
                scanning = false
                if let qr = BikeQR.parse(text) {
                    wifi.store(qr)
                    copied = false
                    showPassword = false
                } else {
                    problem = "Ese código no es el de la moto (no trae la red ni la clave). Escanea el QR de «Conéctese con el teléfono móvil»."
                }
            } onCancel: {
                scanning = false
            }
        }
    }
}

/// Cámara a pantalla completa que lee el primer código QR que ve.
struct QRScannerSheet: View {
    let onCode: (String) -> Void
    let onCancel: () -> Void
    /// 0.9.17: zoom con botones o pellizcando (como en Android).
    @State private var zoom: CGFloat = 1
    @State private var maxZoom: CGFloat = 1
    @State private var denied = AVCaptureDevice.authorizationStatus(for: .video) == .denied
        || AVCaptureDevice.authorizationStatus(for: .video) == .restricted

    /// El botón que corresponde al zoom de ahora.
    private var level: CGFloat { [CGFloat(1), 2, 3, 5].last { $0 <= zoom + 0.05 } ?? 1 }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.ignoresSafeArea()
            if denied {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill").font(.largeTitle).foregroundColor(.white)
                    Text("MotoLink no tiene permiso para usar la cámara.").foregroundColor(.white).multilineTextAlignment(.center)
                    Button("Abrir Ajustes") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .frame(maxHeight: .infinity)
            } else {
                QRCameraView(zoom: $zoom, maxZoom: $maxZoom, onCode: onCode, onDenied: { denied = true }).ignoresSafeArea()
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(Color.white.opacity(0.85), lineWidth: 3)
                    .frame(width: 250, height: 250)
                    .frame(maxHeight: .infinity)
                    .allowsHitTesting(false)
            }
            VStack(spacing: 10) {
                Text("Apunta al código QR de la pantalla de la moto").font(.subheadline.bold()).foregroundColor(.white)
                if !denied && maxZoom >= 2 {
                    HStack(spacing: 12) {
                        ForEach([CGFloat(1), 2, 3, 5].filter { $0 <= maxZoom }, id: \.self) { z in
                            Button("x\(Int(z))") { zoom = z }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 52, height: 52)
                                .background(level == z ? Brand.blue : Color.black.opacity(0.55), in: Circle())
                                .accessibilityLabel("Acercar \(Int(z)) veces")
                        }
                    }
                    Text("Acerca con los botones o pellizcando. Toca el código para enfocarlo.")
                        .font(.caption).foregroundColor(.white).multilineTextAlignment(.center)
                }
                Button("Cancelar", action: onCancel)
                    .buttonStyle(.bordered)
                    .tint(.white)
            }
            .padding(.bottom, 40)
        }
    }
}

private struct QRCameraView: UIViewControllerRepresentable {
    @Binding var zoom: CGFloat
    @Binding var maxZoom: CGFloat
    let onCode: (String) -> Void
    let onDenied: () -> Void

    func makeUIViewController(context: Context) -> QRCameraController {
        let c = QRCameraController()
        c.onCode = onCode
        c.onDenied = onDenied
        c.onZoom = { zoom = $0 }
        c.onReady = { maxZoom = $0 }
        return c
    }

    func updateUIViewController(_ controller: QRCameraController, context: Context) {
        controller.setZoom(zoom)
    }
}

final class QRCameraController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onCode: ((String) -> Void)?
    var onDenied: (() -> Void)?
    var onZoom: ((CGFloat) -> Void)?
    var onReady: ((CGFloat) -> Void)?
    private var camera: AVCaptureDevice?
    private var maxZoom: CGFloat = 1
    private var pinchStart: CGFloat = 1
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "motolink.qr")
    private var preview: AVCaptureVideoPreviewLayer?
    private var done = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: configure()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                DispatchQueue.main.async { ok ? self.configure() : self.onDenied?() }
            }
        default: onDenied?()
        }
    }

    private func configure() {
        guard let device = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }
        session.addInput(input)
        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        if output.availableMetadataObjectTypes.contains(.qr) { output.metadataObjectTypes = [.qr] }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        preview = layer
        queue.async { self.session.startRunning() }
        camera = device
        maxZoom = min(device.activeFormat.videoMaxZoomFactor, 8)
        view.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:))))
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(focus(_:))))
        // Fuera del armado de la vista: SwiftUI no deja cambiar su estado mientras la crea.
        DispatchQueue.main.async { self.onReady?(self.maxZoom) }
    }

    func setZoom(_ z: CGFloat) {
        guard let d = camera else { return }
        let v = min(max(z, 1), maxZoom)
        guard abs(d.videoZoomFactor - v) > 0.01, (try? d.lockForConfiguration()) != nil else { return }
        d.videoZoomFactor = v
        d.unlockForConfiguration()
    }

    @objc private func pinch(_ g: UIPinchGestureRecognizer) {
        guard let d = camera else { return }
        if g.state == .began { pinchStart = d.videoZoomFactor }
        if g.state == .changed { onZoom?(min(max(pinchStart * g.scale, 1), maxZoom)) }
    }

    @objc private func focus(_ g: UITapGestureRecognizer) {
        guard let d = camera, let p = preview?.captureDevicePointConverted(fromLayerPoint: g.location(in: view)),
              (try? d.lockForConfiguration()) != nil else { return }
        if d.isFocusPointOfInterestSupported, d.isFocusModeSupported(.continuousAutoFocus) {
            d.focusPointOfInterest = p
            d.focusMode = .continuousAutoFocus
        }
        if d.isExposurePointOfInterestSupported, d.isExposureModeSupported(.continuousAutoExposure) {
            d.exposurePointOfInterest = p
            d.exposureMode = .continuousAutoExposure
        }
        d.unlockForConfiguration()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preview?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        queue.async { if self.session.isRunning { self.session.stopRunning() } }
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard !done, let code = objects.compactMap({ $0 as? AVMetadataMachineReadableCodeObject }).first?.stringValue else { return }
        done = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        queue.async { self.session.stopRunning() }
        onCode?(code)
    }
}

/// Acceso desde Inicio.
struct BikeWifiLink: View {
    @ObservedObject private var wifi = BikeWifi.shared
    var body: some View {
        NavigationLink {
            BikeWifiScreen()
        } label: {
            Label(wifi.saved == nil ? "Escanear el QR de la moto (clave del Wi-Fi)" : "Clave del Wi-Fi de la moto", systemImage: "qrcode.viewfinder")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .tint(Brand.blue)
    }
}
