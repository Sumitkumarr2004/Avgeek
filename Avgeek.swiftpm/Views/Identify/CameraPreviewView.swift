import SwiftUI
@preconcurrency import AVFoundation

// MARK: - Notification Names

// Custom notifications used to communicate between SwiftUI and the UIKit camera controller
extension Notification.Name {
    static let capturePhoto = Notification.Name("capturePhoto")
    static let zoomLevelChanged = Notification.Name("zoomLevelChanged")
}

// MARK: - Camera Live View

// UIViewControllerRepresentable wrapper that embeds the UIKit camera controller in SwiftUI
struct CameraLiveView: UIViewControllerRepresentable {
    var onCapture: (UIImage) -> Void

    func makeUIViewController(context: Context) -> CameraViewController {
        let vc = CameraViewController()
        vc.onCapture = onCapture
        return vc
    }

    func updateUIViewController(_ uiViewController: CameraViewController, context: Context) {}
}

// MARK: - Camera View Controller

// UIKit controller that owns the AVCaptureSession, handles pinch-to-zoom, and fires captured photos
@MainActor
class CameraViewController: UIViewController {
    var onCapture: ((UIImage) -> Void)?
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var photoOutput = AVCapturePhotoOutput()
    private var currentZoomFactor: CGFloat = 1.0
    private var lastZoomFactor: CGFloat = 1.0

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
        setupZoomGesture()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(capturePhoto),
            name: .capturePhoto,
            object: nil
        )
    }

    // Configures the back camera as input, adds photo output, and starts the capture session on a background thread
    func setupCamera() {
        captureSession = AVCaptureSession()
        captureSession?.sessionPreset = .photo

        guard let backCamera = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: backCamera) else { return }

        captureSession?.addInput(input)
        captureSession?.addOutput(photoOutput)

        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession!)
        previewLayer?.videoGravity = .resizeAspectFill
        previewLayer?.frame = view.bounds
        view.layer.insertSublayer(previewLayer!, at: 0)

        let session = captureSession
        DispatchQueue.global(qos: .background).async {
            session?.startRunning()
        }
    }

    // Attaches a pinch gesture recogniser to the view to handle zoom
    func setupZoomGesture() {
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        view.addGestureRecognizer(pinchGesture)
    }

    // Updates the camera zoom factor as the pinch gesture changes and notifies SwiftUI via NotificationCenter
    @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let device = AVCaptureDevice.default(for: .video) else { return }

        let maxZoom = min(device.activeFormat.videoMaxZoomFactor, 10.0)

        switch gesture.state {
        case .began:
            lastZoomFactor = currentZoomFactor
        case .changed:
            let newZoom = max(1.0, min(lastZoomFactor * gesture.scale, maxZoom))
            do {
                try device.lockForConfiguration()
                device.videoZoomFactor = newZoom
                device.unlockForConfiguration()
                currentZoomFactor = newZoom
                NotificationCenter.default.post(
                    name: .zoomLevelChanged,
                    object: nil,
                    userInfo: ["zoom": newZoom]
                )
            } catch {}
        case .ended, .cancelled:
            lastZoomFactor = currentZoomFactor
        default:
            break
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    @objc func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        captureSession?.stopRunning()
        NotificationCenter.default.removeObserver(self)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Photo Capture Delegate

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    // Called when a photo capture completes — converts raw data to UIImage and fires the onCapture callback
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        DispatchQueue.main.async { [weak self] in
            self?.onCapture?(image)
        }
    }
}
