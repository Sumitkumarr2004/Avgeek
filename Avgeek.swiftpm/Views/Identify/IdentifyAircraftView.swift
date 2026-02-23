import SwiftUI
import PhotosUI

// MARK: - Identify Aircraft View

// Camera-based aircraft identification screen — captures or picks a photo then runs the CoreML classifier
struct IdentifyAircraftView: View {
    @AppStorage("totalAircraftSpotted") private var totalSpotted = 0
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var classificationResult: String = ""
    @State private var confidence: Double = 0.0
    @State private var isClassifying = false
    @State private var navigateToDetail = false
    @State private var showCamera = true
    @State private var showResult = false
    @State private var zoomLevel: CGFloat = 1.0
    @State private var showZoomIndicator = false
    @State private var zoomHideTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            AeroTheme.bgPage
                .ignoresSafeArea()

            if showCamera && selectedImage == nil {
                cameraDefaultView
            } else {
                resultView
            }
        }
        .navigationDestination(isPresented: $navigateToDetail) {
            if let matchedAircraft = AircraftClassifierService.findAircraft(name: classificationResult) {
                AircraftDetailView(aircraft: matchedAircraft)
            } else {
                Text("Details not available")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AeroTheme.bgPage.ignoresSafeArea())
            }
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        selectedImage = image
                        showCamera = false
                    }
                    await classifyImage(image)
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .zoomLevelChanged)) { notification in
            if let zoom = notification.userInfo?["zoom"] as? CGFloat {
                zoomLevel = zoom
                showZoomIndicator = true
                zoomHideTask?.cancel()
                zoomHideTask = Task {
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    if !Task.isCancelled {
                        await MainActor.run {
                            withAnimation(.easeOut(duration: 0.4)) {
                                showZoomIndicator = false
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: Camera View

    // Live camera preview with viewfinder overlay and shutter button
    var cameraDefaultView: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "camera.viewfinder")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AeroTheme.skyGradient)

                Text("Identify Aircraft")
                    .font(.headline.bold())
                    .foregroundStyle(AeroTheme.textPrimary)

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(AeroTheme.bgPage)

            GeometryReader { geo in
                let cameraWidth = geo.size.width
                let cameraHeight = cameraWidth * (4.0 / 3.0)

                ZStack {
                    CameraLiveView(onCapture: { image in
                        selectedImage = image
                        showCamera = false
                        Task { await classifyImage(image) }
                    })
                    .frame(width: cameraWidth, height: cameraHeight)
                    .clipped()

                    VStack {
                        Spacer()
                        HStack {
                            viewfinderCorner().rotationEffect(.degrees(0))
                            Spacer()
                            viewfinderCorner().rotationEffect(.degrees(90))
                        }
                        Spacer()
                        HStack {
                            viewfinderCorner().rotationEffect(.degrees(270))
                            Spacer()
                            viewfinderCorner().rotationEffect(.degrees(180))
                        }
                        Spacer()
                    }
                    .padding(40)

                    VStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("Point at aircraft & tap capture")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                            Text("Pinch to zoom")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.45))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(AeroTheme.overlayLight)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.bottom, 16)
                    }

                    if showZoomIndicator {
                        VStack {
                            HStack {
                                Spacer()
                                Text(String(format: "%.1f×", zoomLevel))
                                    .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(AeroTheme.overlayHUD)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(AeroTheme.accentIndigo.opacity(0.7), lineWidth: 1)
                                    )
                                    .padding(.top, 12)
                                    .padding(.trailing, 12)
                            }
                            Spacer()
                        }
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.25), value: showZoomIndicator)
                    }
                }
                .frame(width: cameraWidth, height: cameraHeight)
            }
            .aspectRatio(3.0/4.0, contentMode: .fit)

            VStack(spacing: 16) {
                HStack {
                    Spacer()

                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        ZStack {
                            Circle()
                                .fill(AeroTheme.skyBlue.opacity(0.15))
                                .frame(width: 56, height: 56)
                            Circle()
                                .stroke(AeroTheme.skyBlue.opacity(0.5), lineWidth: 2)
                                .frame(width: 56, height: 56)
                            Image(systemName: "photo.on.rectangle")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(AeroTheme.skyBlue)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .accessibilityLabel("Choose photo from library")

                    Spacer()

                    Button {
                        NotificationCenter.default.post(name: .capturePhoto, object: nil)
                    } label: {
                        ZStack {
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [AeroTheme.accentIndigo, AeroTheme.skyBlue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 4
                                )
                                .frame(width: 80, height: 80)

                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 64, height: 64)

                            Image(systemName: "camera.fill")
                                .font(.title.weight(.semibold))
                                .foregroundStyle(.white)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .accessibilityLabel("Capture photo to identify aircraft")

                    Spacer()

                    Circle()
                        .fill(Color.clear)
                        .frame(width: 56, height: 56)

                    Spacer()
                }
            }
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        AeroTheme.bgPage,
                        AeroTheme.bgGlassBottom
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            Spacer()
        }
    }

    // Draws one L-shaped corner of the viewfinder targeting overlay
    func viewfinderCorner() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(AeroTheme.accentIndigo)
                .frame(width: 24, height: 3)
            Rectangle()
                .fill(AeroTheme.accentIndigo)
                .frame(width: 3, height: 24)
        }
    }

    // MARK: Result View

    // Shows the captured photo alongside the classification result card
    var resultView: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Text("Identify Aircraft")
                    .font(.headline.bold())
                    .foregroundStyle(AeroTheme.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 20)
                    .shadow(color: AeroTheme.glowColor.opacity(0.3), radius: 12, y: 6)
            }

            if isClassifying {
                classifyingIndicator
                    .padding(.horizontal, 20)
            } else if !classificationResult.isEmpty {
                resultCard
                    .padding(.horizontal, 20)
            }

            Spacer()

            Button {
                selectedImage = nil
                classificationResult = ""
                confidence = 0.0
                showCamera = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                        .font(.callout.weight(.semibold))
                        .accessibilityHidden(true)
                    Text("Retake")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [AeroTheme.glass, AeroTheme.glass.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AeroTheme.glassBorder, lineWidth: 1)
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("Retake photo")
            .accessibilityHint("Returns to the camera to take a new photo")
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
    }

    // Spinner shown while the CoreML model is processing the image
    var classifyingIndicator: some View {
        HStack(spacing: 12) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: AeroTheme.skyBlue))
                .scaleEffect(1.1)
                .accessibilityHidden(true)

            Text("Analyzing aircraft...")
                .font(.subheadline)
                .foregroundStyle(AeroTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .glassCard()
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Analyzing aircraft, please wait.")
    }

    // Displays the top classification result with confidence score and a link to the detail page
    var resultCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(AeroTheme.statusSuccess)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(classificationResult)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(AeroTheme.textPrimary)

                    Text("Confidence: \(String(format: "%.1f%%", confidence * 100))")
                        .font(.caption)
                        .foregroundStyle(
                            confidence > 0.8 ? AeroTheme.statusSuccess :
                            confidence > 0.5 ? AeroTheme.statusWarning : AeroTheme.statusError
                        )
                }

                Spacer()
            }
            .padding(16)
            .glassCard()
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Identified as \(classificationResult). Confidence \(String(format: "%.0f", confidence * 100)) percent.")

            Button {
                navigateToDetail = true
            } label: {
                HStack(spacing: 8) {
                    Text("View Aircraft Details")
                        .font(.headline)
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.body)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [AeroTheme.accentIndigo, AeroTheme.skyBlue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: AeroTheme.accentIndigo.opacity(0.5), radius: 10, y: 5)
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("View details for \(classificationResult)")
            .accessibilityHint("Opens the full aircraft specification page")
        }
    }

    // MARK: Classification

    // Passes the image to AircraftClassifierService, updates state, and logs the sighting if successful
    func classifyImage(_ image: UIImage) async {
        await MainActor.run {
            isClassifying = true
            classificationResult = ""
            confidence = 0.0
        }

        let result = await AircraftClassifierService.classifyImage(image)

        await MainActor.run {
            classificationResult = result.result
            confidence = result.confidence

            if !classificationResult.isEmpty && classificationResult != "No results found" {
                totalSpotted += 1
                SpottedHistoryManager.shared.addLog(aircraftName: classificationResult)
            }

            isClassifying = false
        }
    }
}

#Preview {
    NavigationStack {
        IdentifyAircraftView()
    }
}
