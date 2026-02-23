import SwiftUI
import AVFoundation

// MARK: - Flight Visualizer View

// Interactive flight simulator that steps through takeoff → climb → cruise → descent → landing
struct FlightVisualizerView: View {
    @State private var selectedAircraft: VisualizerAircraft = VisualizerAircraft.library[0]
    @State private var model: FlightSimulationModel
    @State private var simState: SimulationState = .idle
    @State private var currentPhaseIndex = 0
    @State private var phaseStartTime: Date?
    @State private var pausedElapsed: TimeInterval = 0
    @State private var simulationTimer: Timer?
    @State private var showAircraftPicker = false
    @State private var showTooltip: MetricTooltip? = nil
    @State private var showFunFact = false
    @State private var audioPlayer: AVAudioPlayer?
    @State private var engineHum: AVAudioPlayer?

    @State private var hapticTimer: Timer?
    @State private var hapticTickCount: Int = 0

    @State private var impactLight  = UIImpactFeedbackGenerator(style: .light)
    @State private var impactMedium = UIImpactFeedbackGenerator(style: .medium)
    @State private var impactHeavy  = UIImpactFeedbackGenerator(style: .heavy)
    @State private var impactRigid  = UIImpactFeedbackGenerator(style: .rigid)
    @State private var impactSoft   = UIImpactFeedbackGenerator(style: .soft)
    @State private var notification = UINotificationFeedbackGenerator()

    init() {
        let aircraft = VisualizerAircraft.library[0]
        _model = State(initialValue: FlightSimulationModel(aircraft: aircraft))
    }

    var isSimulating: Bool { simState == .running }
    var isPaused:     Bool { simState == .paused  }
    var isIdle:       Bool { simState == .idle    }
    var isCompleted:  Bool { simState == .completed }

    var body: some View {
        ZStack {
            backgroundGradient

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerSection
                    aircraftSelectionCard
                    visualizerSection
                    controlButtonsSection
                    metricsSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }

            if let tip = showTooltip {
                tooltipOverlay(tip)
            }

            if showFunFact {
                funFactOverlay
            }
        }
        .sheet(isPresented: $showAircraftPicker) {
            aircraftPickerSheet
        }
        .onDisappear {
            stopSimulation()
        }
    }

    var backgroundGradient: some View {
        LinearGradient(
            colors: [
                AeroTheme.bgPage,
                AeroTheme.bgPageDeep
            ],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: Header

    var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Image(systemName: "airplane.circle.fill")
                        .font(.title.weight(.semibold))
                        .foregroundStyle(AeroTheme.skyGradient)
                        .accessibilityHidden(true)
                    Text("Flight Visualizer")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AeroTheme.textPrimary, AeroTheme.skyBlue],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                }
                Text("Real-time flight simulator")
                    .font(.caption)
                    .foregroundStyle(AeroTheme.textSecondary)
            }
            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    showFunFact.toggle()
                }
            } label: {
                Image(systemName: showFunFact ? "lightbulb.fill" : "lightbulb")
                    .font(.title2)
                    .foregroundStyle(AeroTheme.textPrimary)
                    .frame(width: 44, height: 44)
                    .glassCard(cornerRadius: 22)
                    .opacity(showFunFact ? 1 : 0.5)
            }
            .accessibilityLabel(showFunFact ? "Hide fun fact" : "Show fun fact")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Fun Fact Overlay

    // Bottom sheet overlay showing an interesting fact about the selected aircraft
    var funFactOverlay: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        showFunFact = false
                    }
                }

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(.body)
                            .foregroundStyle(AeroTheme.statusCaution)
                            .accessibilityHidden(true)
                        Text("Did You Know?")
                            .font(.headline.bold())
                            .foregroundStyle(AeroTheme.textPrimary)
                    }
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                            showFunFact = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AeroTheme.textSecondary)
                    }
                    .accessibilityLabel("Close fun fact")
                }

                Text(selectedAircraft.funFact)
                    .font(.subheadline)
                    .foregroundStyle(AeroTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
            }
            .padding(24)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(AeroTheme.bgSurface)
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AeroTheme.accentIndigo.opacity(0.20),
                                    AeroTheme.skyBlue.opacity(0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    AeroTheme.accentIndigo.opacity(0.50),
                                    AeroTheme.skyBlue.opacity(0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .transition(.opacity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Fun fact: \(selectedAircraft.funFact)")
    }

    // MARK: Aircraft Selection Card

    // Tappable card showing the current aircraft — opens the picker sheet
    var aircraftSelectionCard: some View {
        Button {
            showAircraftPicker = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(selectedAircraft.color.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: selectedAircraft.icon)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(selectedAircraft.color)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedAircraft.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(AeroTheme.textPrimary)
                    HStack(spacing: 6) {
                        Text(selectedAircraft.manufacturer)
                            .font(.caption2)
                            .foregroundStyle(AeroTheme.textSecondary)
                        Circle()
                            .fill(AeroTheme.textSecondary.opacity(0.5))
                            .frame(width: 3, height: 3)
                            .accessibilityHidden(true)
                        Text(selectedAircraft.type)
                            .font(.caption2)
                            .foregroundStyle(AeroTheme.textSecondary)
                        Circle()
                            .fill(AeroTheme.textSecondary.opacity(0.5))
                            .frame(width: 3, height: 3)
                            .accessibilityHidden(true)
                        Text("\(selectedAircraft.engineCount) engine\(selectedAircraft.engineCount > 1 ? "s" : "")")
                            .font(.caption2)
                            .foregroundStyle(selectedAircraft.color.opacity(0.9))
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AeroTheme.textSecondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .glassCard()
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(SimulatorScaleButtonStyle())
        .disabled(isSimulating)
        .accessibilityLabel("Selected aircraft: \(selectedAircraft.name). Tap to change.")
        .accessibilityHint("Opens aircraft selection sheet")
    }

    // MARK: Visualizer Canvas

    // The main flight canvas — draws stars, altitude grid lines, and an animated aircraft icon
    var visualizerSection: some View {
        ZStack {
                LinearGradient(
                    colors: [
                        AeroTheme.bgSurface.opacity(0.7),
                        AeroTheme.bgPageDeep.opacity(0.95)
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))

                starsDecoration
                altitudeGridLines

                VStack {
                    Spacer()
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [AeroTheme.accentIndigo.opacity(0.6), .clear],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(height: 1.5)
                        .padding(.bottom, 18)
                }

                GeometryReader { geo in
                    let xFrac = calculateXPosition()
                    let yFrac = calculateYPosition()
                    let xPos  = geo.size.width  * xFrac - 16
                    let yPos  = geo.size.height * yFrac - 16

                    ZStack {
                        Image(systemName: selectedAircraft.icon)
                            .font(.title.weight(.bold))
                            .foregroundStyle(selectedAircraft.color)
                            .blur(radius: 10)
                            .opacity(isSimulating ? 0.7 : 0.3)
                        Image(systemName: selectedAircraft.icon)
                            .font(.title.weight(.bold))
                            .foregroundStyle(selectedAircraft.color)
                            .shadow(color: selectedAircraft.color.opacity(0.9), radius: 12)
                    }
                    .rotationEffect(calculateRotation())
                    .offset(x: xPos, y: yPos)
                    .accessibilityLabel("Aircraft at \(Int(model.altitude)) metres altitude, \(Int(model.speed)) km/h")
                }

                VStack {
                    HStack {
                        Spacer()
                        Label(model.currentPhase.rawValue, systemImage: model.currentPhase.icon)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(model.currentPhase.color.opacity(0.9))
                                    .shadow(color: model.currentPhase.color.opacity(0.5), radius: 6)
                            )
                            .padding(10)
                    }
                    Spacer()
                }

                VStack {
                    Spacer()
                    HStack(spacing: 16) {
                        Label("\(Int(model.speed)) km/h", systemImage: "speedometer")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(AeroTheme.skyBlue)
                        Label("\(Int(model.altitude)) m", systemImage: "arrow.up.circle")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(AeroTheme.accentIndigo)
                        if model.distance > 0 {
                            Label("\(Int(model.distance)) km", systemImage: "arrow.forward")
                                .font(.system(.caption, design: .monospaced).weight(.bold))
                                .foregroundStyle(AeroTheme.statusSuccess.opacity(0.85))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.7)))
                    .padding(.bottom, 6)
                }

                if isPaused {
                    Color.black.opacity(0.35)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    Image(systemName: "pause.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.7))
                }

                if isCompleted {
                    Color.black.opacity(0.45)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    VStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.largeTitle)
                            .foregroundStyle(AeroTheme.statusSuccess)
                        Text("Flight Complete")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(height: 175)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [AeroTheme.accentIndigo.opacity(0.4), AeroTheme.skyBlue.opacity(0.2)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
        .shadow(color: AeroTheme.glowColor.opacity(0.25), radius: 14, y: 6)
        .animation(.easeInOut(duration: 0.3), value: simState)
    }

    // Deterministic pseudo-random star field for the sky background
    var starsDecoration: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<20, id: \.self) { i in
                    let x = CGFloat((i * 37 + 11) % 100) / 100.0
                    let y = CGFloat((i * 53 + 7)  % 60)  / 100.0
                    let size = CGFloat((i % 3) + 1) * 0.8
                    Circle()
                        .fill(Color.white.opacity(0.25 + Double(i % 3) * 0.1))
                        .frame(width: size, height: size)
                        .position(
                            x: geo.size.width  * x,
                            y: geo.size.height * y
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // Faint horizontal lines with altitude labels to give vertical reference in the canvas
    var altitudeGridLines: some View {
        VStack(spacing: 0) {
            ForEach(0..<4) { i in
                HStack {
                    let altLabel = Int(selectedAircraft.cruiseAltitude * Double(3 - i) / 3)
                    Text("\(altLabel) m")
                        .font(.caption2)
                        .foregroundStyle(AeroTheme.textSecondary.opacity(0.4))
                        .padding(.leading, 8)
                    Rectangle()
                        .fill(AeroTheme.textSecondary.opacity(0.06))
                        .frame(height: 0.5)
                }
                if i < 3 { Spacer() }
            }
        }
        .padding(.vertical, 12)
        .accessibilityHidden(true)
    }

    // MARK: Controls

    // Start/pause and reset buttons
    var controlButtonsSection: some View {
        HStack(spacing: 12) {
            Button {
                if isSimulating {
                    pauseSimulation()
                } else {
                    if isCompleted { resetSimulation() }
                    startOrResume()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isSimulating ? "pause.fill" : "play.fill")
                        .font(.body.weight(.bold))
                    Text(isSimulating ? "Stop" : (isPaused ? "Resume" : "Start"))
                        .font(.footnote.weight(.bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    LinearGradient(
                        colors: isSimulating
                            ? [AeroTheme.statusError.opacity(0.85), AeroTheme.statusWarning.opacity(0.80)]
                            : [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(
                    color: (isSimulating ? AeroTheme.statusError : AeroTheme.accentIndigo).opacity(0.45),
                    radius: 8, y: 4
                )
                .animation(.easeInOut(duration: 0.2), value: isSimulating)
            }
            .buttonStyle(SimulatorScaleButtonStyle())
            .accessibilityLabel(isSimulating ? "Stop" : (isPaused ? "Resume" : "Start"))

            Button {
                resetSimulation()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.body.weight(.bold))
                    Text("Reset")
                        .font(.footnote.weight(.bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    LinearGradient(
                        colors: [AeroTheme.skyBlue.opacity(0.85), AeroTheme.accentIndigo.opacity(0.70)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: AeroTheme.skyBlue.opacity(0.40), radius: 8, y: 4)
            }
            .disabled(!isPaused)
            .opacity(isPaused ? 1.0 : 0.35)
            .buttonStyle(SimulatorScaleButtonStyle())
            .accessibilityLabel("Reset")
        }
    }

    // Compact phase progress stepper shown inside the metrics section
    var flightProgressCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                ForEach(Array(FlightPhase.allCases.enumerated()), id: \.element) { index, phase in
                    HStack(spacing: 0) {
                        ZStack {
                            Circle()
                                .stroke(phase.color.opacity(index <= currentPhaseIndex ? 0.5 : 0.2), lineWidth: 1.5)
                                .frame(width: 24, height: 24)

                            if index < currentPhaseIndex {
                                Circle().fill(phase.color).frame(width: 24, height: 24)
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                            } else if index == currentPhaseIndex {
                                Circle().fill(phase.color.opacity(0.25)).frame(width: 24, height: 24)
                                Circle().fill(phase.color).frame(width: 14, height: 14)
                                if isSimulating {
                                    Circle()
                                        .stroke(phase.color.opacity(0.4), lineWidth: 1.5)
                                        .frame(width: 24, height: 24)
                                        .scaleEffect(isSimulating ? 1.2 : 1.0)
                                        .opacity(isSimulating ? 0 : 1)
                                        .animation(.easeOut(duration: 1).repeatForever(autoreverses: false), value: isSimulating)
                                }
                            } else {
                                Circle().fill(AeroTheme.textSecondary.opacity(0.18)).frame(width: 12, height: 12)
                            }
                        }

                        if index < FlightPhase.allCases.count - 1 {
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(AeroTheme.textSecondary.opacity(0.15))
                                    .frame(height: 2)
                                if index < currentPhaseIndex {
                                    Rectangle()
                                        .fill(phase.color.opacity(0.6))
                                        .frame(height: 2)
                                } else if index == currentPhaseIndex {
                                    GeometryReader { g in
                                        Rectangle()
                                            .fill(phase.color.opacity(0.7))
                                            .frame(width: g.size.width * model.phaseProgress, height: 2)
                                    }
                                    .frame(height: 2)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 1))
                        }
                    }
                }
            }

            HStack(spacing: 0) {
                ForEach(Array(FlightPhase.allCases.enumerated()), id: \.element) { index, phase in
                    Text(phase.rawValue)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(index <= currentPhaseIndex ? AeroTheme.textPrimary : AeroTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(12)
        .glassCard()
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: Phase Progress

    // Larger phase stepper with per-phase percentage and an educational blurb
    var phaseProgressSection: some View {
        VStack(spacing: 12) {
            Text("Flight Progress")
                .font(.headline)
                .foregroundStyle(AeroTheme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 14) {
                HStack(spacing: 0) {
                    ForEach(Array(FlightPhase.allCases.enumerated()), id: \.element) { index, phase in
                        HStack(spacing: 0) {
                            ZStack {
                                Circle()
                                    .stroke(phase.color.opacity(index <= currentPhaseIndex ? 0.5 : 0.2), lineWidth: 2)
                                    .frame(width: 34, height: 34)

                                if index < currentPhaseIndex {
                                    Circle().fill(phase.color).frame(width: 34, height: 34)
                                    Image(systemName: "checkmark")
                                        .font(.footnote.weight(.bold))
                                        .foregroundStyle(.white)
                                } else if index == currentPhaseIndex {
                                    Circle().fill(phase.color.opacity(0.25)).frame(width: 34, height: 34)
                                    Circle().fill(phase.color).frame(width: 22, height: 22)
                                    if isSimulating {
                                        Circle()
                                            .stroke(phase.color.opacity(0.4), lineWidth: 2)
                                            .frame(width: 34, height: 34)
                                            .scaleEffect(isSimulating ? 1.25 : 1.0)
                                            .opacity(isSimulating ? 0 : 1)
                                            .animation(.easeOut(duration: 1).repeatForever(autoreverses: false), value: isSimulating)
                                    }
                                } else {
                                    Circle().fill(AeroTheme.textSecondary.opacity(0.18)).frame(width: 18, height: 18)
                                }
                            }
                            .accessibilityLabel("\(phase.rawValue): \(index < currentPhaseIndex ? "complete" : index == currentPhaseIndex ? "active" : "pending")")

                            if index < FlightPhase.allCases.count - 1 {
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(AeroTheme.textSecondary.opacity(0.15))
                                        .frame(height: 3)
                                    if index < currentPhaseIndex {
                                        Rectangle()
                                            .fill(phase.color.opacity(0.6))
                                            .frame(height: 3)
                                    } else if index == currentPhaseIndex {
                                        GeometryReader { g in
                                            Rectangle()
                                                .fill(phase.color.opacity(0.7))
                                                .frame(width: g.size.width * model.phaseProgress, height: 3)
                                        }
                                        .frame(height: 3)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .clipShape(RoundedRectangle(cornerRadius: 1.5))
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)

                HStack(spacing: 0) {
                    ForEach(Array(FlightPhase.allCases.enumerated()), id: \.element) { index, phase in
                        VStack(spacing: 3) {
                            Text(phase.rawValue)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(index <= currentPhaseIndex ? AeroTheme.textPrimary : AeroTheme.textSecondary)
                            if index == currentPhaseIndex && (isSimulating || isPaused) {
                                Text("\(Int(model.phaseProgress * 100))%")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(phase.color)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 4)

                if isSimulating || isPaused {
                    HStack(spacing: 6) {
                        Image(systemName: model.currentPhase.icon)
                            .font(.caption)
                            .foregroundStyle(model.currentPhase.color)
                            .accessibilityHidden(true)
                        Text(model.currentPhase.educationalBlurb)
                            .font(.caption)
                            .foregroundStyle(AeroTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 4)
                    .transition(.opacity)
                }
            }
            .padding(16)
            .glassCard()
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: Metrics

    // Four live metric cards: drag, fuel rate, air density, efficiency
    var metricsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Performance Metrics")
                    .font(.headline)
                    .foregroundStyle(AeroTheme.textPrimary)
                Spacer()
                Text("Tap metric for info")
                    .font(.caption2)
                    .foregroundStyle(AeroTheme.textSecondary.opacity(0.6))
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                metricCard(
                    title: "Drag Force", value: String(format: "%.1f", model.dragForce),
                    unit: "kN", icon: "wind", color: AeroTheme.statusError,
                    tooltip: .drag
                )
                metricCard(
                    title: "Fuel Rate", value: String(format: "%.0f", model.fuelConsumptionRate),
                    unit: "L/h", icon: "fuelpump.fill", color: AeroTheme.statusWarning,
                    tooltip: .fuelRate
                )
                metricCard(
                    title: "Air Density", value: String(format: "%.3f", model.airDensity),
                    unit: "kg/m³", icon: "cloud.fill", color: AeroTheme.skyBlue,
                    tooltip: .density
                )
                metricCard(
                    title: "Efficiency", value: String(format: "%.0f", model.efficiency),
                    unit: "%", icon: "chart.line.uptrend.xyaxis", color: AeroTheme.statusSuccess,
                    tooltip: .efficiency
                )
            }

            flightProgressCard
        }
    }

    // Reusable metric card — tapping it toggles the tooltip overlay for that metric
    func metricCard(title: String, value: String, unit: String,
                    icon: String, color: Color, tooltip: MetricTooltip) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                showTooltip = showTooltip == tooltip ? nil : tooltip
            }
        } label: {
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(color)
                        .accessibilityHidden(true)
                    Text(title)
                        .font(.caption.bold())
                        .foregroundStyle(AeroTheme.textSecondary)
                    Spacer()
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(AeroTheme.textSecondary.opacity(0.5))
                        .accessibilityHidden(true)
                }
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(value)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(AeroTheme.textPrimary)
                        .contentTransition(.numericText())
                    Text(unit)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AeroTheme.textSecondary)
                    Spacer()
                }
            }
            .padding(12)
            .glassCard(cornerRadius: 12)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(showTooltip == tooltip ? color.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title): \(value) \(unit). Tap for explanation.")
    }

    // Fuel gauge card with a colour-coded progress bar (green → amber → red)
    var fuelCard: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "drop.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AeroTheme.statusFuel)
                    .accessibilityHidden(true)
                Text("Fuel")
                    .font(.caption.bold())
                    .foregroundStyle(AeroTheme.textSecondary)
                Spacer()
            }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(Int(model.fuelRemaining))")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(
                        model.fuelRemaining > 30 ? AeroTheme.textPrimary :
                        model.fuelRemaining > 15 ? AeroTheme.statusWarning : AeroTheme.statusError
                    )
                    .contentTransition(.numericText())
                Text("%")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AeroTheme.textSecondary)
                Spacer()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: model.fuelRemaining > 30 ? [AeroTheme.statusFuel, AeroTheme.skyBlue]
                                      : model.fuelRemaining > 15 ? [AeroTheme.statusWarning, AeroTheme.statusCaution]
                                      : [AeroTheme.statusError, AeroTheme.statusWarning],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * (model.fuelRemaining / 100.0), height: 8)
                        .animation(.linear(duration: 0.3), value: model.fuelRemaining)
                }
            }
            .frame(height: 8)
        }
        .padding(12)
        .glassCard(cornerRadius: 12)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Fuel remaining: \(Int(model.fuelRemaining)) percent")
    }

    // Bottom-anchored overlay explaining the selected metric's formula and meaning
    func tooltipOverlay(_ tip: MetricTooltip) -> some View {
        VStack {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: tip.icon)
                        .foregroundStyle(tip.color)
                        .accessibilityHidden(true)
                    Text(tip.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(AeroTheme.textPrimary)
                    Spacer()
                    Button {
                        withAnimation { showTooltip = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AeroTheme.textSecondary)
                    }
                    .accessibilityLabel("Close tooltip")
                }
                Text(tip.formula)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(tip.color)
                Text(tip.explanation)
                    .font(.caption)
                    .foregroundStyle(AeroTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AeroTheme.bgSurfaceMid)
                    .shadow(color: .black.opacity(0.7), radius: 20, y: -8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(tip.color.opacity(0.35), lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .accessibilityElement(children: .contain)
    }

    // MARK: Aircraft Picker Sheet

    // Sheet listing all visualizer aircraft grouped by category
    var aircraftPickerSheet: some View {
        ZStack {
            AeroTheme.bgSheet.ignoresSafeArea()
            VStack(spacing: 0) {
                Capsule()
                    .fill(AeroTheme.textSecondary.opacity(0.3))
                    .frame(width: 36, height: 4)
                    .padding(.top, 10)
                    .padding(.bottom, 14)
                    .accessibilityHidden(true)

                HStack {
                    Text("Select Aircraft")
                        .font(.title2.bold())
                        .foregroundStyle(AeroTheme.textPrimary)
                    Spacer()
                    Button {
                        showAircraftPicker = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(AeroTheme.textSecondary)
                    }
                    .accessibilityLabel("Close aircraft selection")
                }
                .padding(.horizontal)
                .padding(.bottom, 16)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(groupedAircraft, id: \.0) { category, aircraft in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(category)
                                    .font(.caption.bold())
                                    .foregroundStyle(AeroTheme.textSecondary)
                                    .padding(.leading, 4)
                                ForEach(aircraft) { ac in
                                    aircraftRow(aircraft: ac)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    // Groups the visualizer aircraft library by category in a defined display order
    var groupedAircraft: [(String, [VisualizerAircraft])] {
        var dict: [(String, [VisualizerAircraft])] = []
        let order: [VisualizerAircraft.AircraftCategory] = [
            .commercial, .widebody, .businessJet, .lightAircraft,
            .militaryFighter, .militaryTransport, .regional
        ]
        for cat in order {
            let filtered = VisualizerAircraft.library.filter { $0.category == cat }
            if !filtered.isEmpty {
                dict.append((cat.rawValue, filtered))
            }
        }
        return dict
    }

    // A single selectable row in the aircraft picker — resets the simulation on selection
    func aircraftRow(aircraft: VisualizerAircraft) -> some View {
        Button {
            selectedAircraft = aircraft
            var m = FlightSimulationModel(aircraft: aircraft)
            m.reset()
            model = m
            simState = .idle
            currentPhaseIndex = 0
            showAircraftPicker = false
            showFunFact = false
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(aircraft.categoryColor.opacity(0.2))
                        .frame(width: 52, height: 52)
                    Image(systemName: aircraft.icon)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(aircraft.categoryColor)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(aircraft.name)
                        .font(.headline)
                        .foregroundStyle(AeroTheme.textPrimary)
                    Text(aircraft.manufacturer)
                        .font(.subheadline)
                        .foregroundStyle(AeroTheme.textSecondary)
                    HStack(spacing: 10) {
                        Label("\(Int(aircraft.cruiseSpeed)) km/h", systemImage: "speedometer")
                        Label("\(aircraft.engineCount) eng", systemImage: "flame")
                        Label("\(Int(aircraft.cruiseAltitude)) m", systemImage: "arrow.up")
                    }
                    .font(.caption2)
                    .foregroundStyle(AeroTheme.textSecondary)
                }

                Spacer()

                if selectedAircraft.id == aircraft.id {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(aircraft.categoryColor)
                        .accessibilityHidden(true)
                }
            }
            .padding(14)
            .glassCard(cornerRadius: 14)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(SimulatorScaleButtonStyle())
        .accessibilityLabel("\(aircraft.name) by \(aircraft.manufacturer). \(Int(aircraft.cruiseSpeed)) km/h cruise. \(selectedAircraft.id == aircraft.id ? "Currently selected." : "")")
    }

    // MARK: Simulation Control

    // Starts a fresh simulation or resumes from the paused time offset
    func startOrResume() {
        if isPaused {
            phaseStartTime = Date().addingTimeInterval(-pausedElapsed)
            pausedElapsed = 0
        } else {
            currentPhaseIndex = 0
            phaseStartTime = Date()
            var m = model
            m.currentPhase = FlightPhase.allCases[0]
            m.updateForPhase(progress: 0)
            model = m
        }
        simState = .running
        startHapticEngine()
        scheduleTimer()
    }

    // Saves elapsed time and invalidates the timer so the simulation can be resumed later
    func pauseSimulation() {
        guard isSimulating else { return }
        if let start = phaseStartTime {
            pausedElapsed = Date().timeIntervalSince(start)
        }
        impactSoft.impactOccurred(intensity: 0.7)
        simState = .paused
        simulationTimer?.invalidate()
        simulationTimer = nil
        stopHapticEngine()
    }

    // Hard-stops the simulation and discards all timing state
    func stopSimulation() {
        simulationTimer?.invalidate()
        simulationTimer = nil
        phaseStartTime = nil
        pausedElapsed = 0
        simState = .idle
        stopHapticEngine()
    }

    // Stops the simulation and resets all model values to their initial state
    func resetSimulation() {
        stopSimulation()
        currentPhaseIndex = 0
        withAnimation(.easeInOut(duration: 0.35)) {
            var m = model
            m.reset()
            model = m
        }
        simState = .idle
        showFunFact = false
        showTooltip = nil
        impactRigid.impactOccurred(intensity: 0.5)
    }

    // Creates a 50ms repeating timer that drives the simulation tick
    func scheduleTimer() {
        simulationTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            MainActor.assumeIsolated {
                self.updateSimulation()
            }
        }
    }

    // Called every tick — advances phase progress, updates model values, and burns fuel proportionally
    func updateSimulation() {
        guard let startTime = phaseStartTime else { return }

        let currentPhase = FlightPhase.allCases[currentPhaseIndex]
        let elapsed  = Date().timeIntervalSince(startTime)
        let progress = min(elapsed / currentPhase.duration, 1.0)

        withAnimation(.linear(duration: 0.05)) {
            var m = model
            m.currentPhase = currentPhase
            m.updateForPhase(progress: progress)

            let burnPerSecond = m.fuelConsumptionRate / 3600.0
            let capacityLitres = m.aircraft.fuelCapacity
            let percentPerSecond = (burnPerSecond / capacityLitres) * 100.0
            m.fuelRemaining = max(0, m.fuelRemaining - percentPerSecond * 0.05)

            m.elapsedSeconds += 0.05
            model = m
        }

        if progress >= 1.0 {
            if currentPhaseIndex < FlightPhase.allCases.count - 1 {
                advancePhase()
            } else {
                completeSimulation()
            }
        }
    }

    // Moves to the next flight phase and fires a haptic transition
    func advancePhase() {
        let nextIndex = currentPhaseIndex + 1
        let nextPhase = FlightPhase.allCases[nextIndex]
        firePhaseTransitionHaptic(to: nextPhase)
        currentPhaseIndex = nextIndex
        phaseStartTime = Date()
        withAnimation(.easeInOut(duration: 0.4)) {
            var m = model
            m.currentPhase = nextPhase
            m.phaseProgress = 0
            m.updateForPhase(progress: 0)
            model = m
        }
    }

    // Cleans up the timer, fires a success haptic, and marks the simulation as complete
    func completeSimulation() {
        simulationTimer?.invalidate()
        simulationTimer = nil
        phaseStartTime = nil
        stopHapticEngine()
        impactHeavy.impactOccurred(intensity: 1.0)
        impactMedium.impactOccurred(intensity: 0.7)
        notification.notificationOccurred(.success)
        withAnimation(.spring(response: 0.5)) {
            simState = .completed
        }
    }

    // Fires a phase-appropriate haptic when the simulation moves to a new phase
    func firePhaseTransitionHaptic(to phase: FlightPhase) {
        switch phase {
        case .takeoff:
            impactMedium.impactOccurred(intensity: 0.9)

        case .climb:
            impactHeavy.impactOccurred(intensity: 1.0)

        case .cruise:
            impactMedium.impactOccurred(intensity: 0.65)

        case .descent:
            impactRigid.impactOccurred(intensity: 0.85)
            impactRigid.impactOccurred(intensity: 0.5)

        case .landing:
            impactHeavy.impactOccurred(intensity: 0.95)
        }
    }

    // Warms up all haptic generators and starts the speed-driven haptic timer
    func startHapticEngine() {
        hapticTickCount = 0
        hapticTimer?.invalidate()
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        impactRigid.prepare()
        impactSoft.prepare()
        impactHeavy.impactOccurred(intensity: 0.9)
        hapticTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            MainActor.assumeIsolated {
                self.fireSpeedHapticIfNeeded()
            }
        }
    }

    // Cancels the haptic timer
    func stopHapticEngine() {
        hapticTimer?.invalidate()
        hapticTimer = nil
        hapticTickCount = 0
    }

    // Fires a haptic whose intensity and frequency scale with the aircraft's normalised speed
    func fireSpeedHapticIfNeeded() {
        hapticTickCount += 1
        let phase = model.currentPhase

        if phase == .cruise {
            guard hapticTickCount % 50 == 0 else { return }
            impactMedium.impactOccurred(intensity: 0.8)
            return
        }

        let maxSpeed = selectedAircraft.cruiseSpeed
        let speed    = max(0, model.speed)
        let norm     = min(speed / maxSpeed, 1.0)

        guard norm > 0.01 else { return }

        let maxInterval = 10
        let minInterval = 1
        let interval = max(minInterval, Int((Double(maxInterval) * (1.0 - Double(norm))).rounded()) + minInterval)

        guard hapticTickCount % interval == 0 else { return }

        switch phase {
        case .takeoff:
            let intensity = CGFloat(0.4 + norm * 0.6)
            if norm < 0.35 {
                impactLight.impactOccurred(intensity: intensity)
            } else if norm < 0.70 {
                impactMedium.impactOccurred(intensity: intensity)
            } else {
                impactHeavy.impactOccurred(intensity: intensity)
            }

        case .climb:
            let intensity = CGFloat(0.55 + norm * 0.45)
            if norm > 0.65 {
                impactMedium.impactOccurred(intensity: intensity)
            } else {
                impactHeavy.impactOccurred(intensity: intensity)
            }

        case .descent:
            let intensity = CGFloat(0.35 + norm * 0.55)
            if norm > 0.55 {
                impactMedium.impactOccurred(intensity: intensity)
            } else {
                impactLight.impactOccurred(intensity: intensity)
            }

        case .landing:
            let intensity = CGFloat(0.25 + norm * 0.55)
            impactLight.impactOccurred(intensity: intensity)

        case .cruise:
            break
        }
    }

    // MARK: Position Helpers

    // Maps the current phase and progress to a horizontal position (0–1) in the canvas
    func calculateXPosition() -> CGFloat {
        let p = CGFloat(model.phaseProgress)
        switch model.currentPhase {
        case .takeoff: return 0.05 + 0.13 * p
        case .climb:   return 0.18 + 0.17 * p
        case .cruise:  return 0.35 + 0.30 * p
        case .descent: return 0.65 + 0.15 * p
        case .landing: return 0.80 + 0.10 * p
        }
    }

    // Maps current altitude to a vertical position — higher altitude = lower Y fraction
    func calculateYPosition() -> CGFloat {
        let maxAlt = max(1, selectedAircraft.cruiseAltitude)
        let norm = model.altitude / maxAlt
        return CGFloat(1.0 - norm) * 0.62 + 0.12
    }

    // Returns a nose-up/nose-down rotation angle matching the current flight phase
    func calculateRotation() -> Angle {
        let p = model.phaseProgress
        switch model.currentPhase {
        case .takeoff:
            return p < 0.6 ? .degrees(0) : .degrees(-12 * ((p - 0.6) / 0.4))
        case .climb:
            return .degrees(-22)
        case .cruise:
            return .degrees(0)
        case .descent:
            return .degrees(18)
        case .landing:
            return .degrees(14 * (1.0 - p))
        }
    }
}

// MARK: - Metric Tooltip

// Enum backing each tappable metric card — carries title, icon, formula, and explanation
enum MetricTooltip: Equatable {
    case drag, fuelRate, density, efficiency

    var title: String {
        switch self {
        case .drag:       return "Drag Force"
        case .fuelRate:   return "Fuel Burn Rate"
        case .density:    return "Air Density"
        case .efficiency: return "Flight Efficiency"
        }
    }
    var icon: String {
        switch self {
        case .drag:       return "wind"
        case .fuelRate:   return "fuelpump.fill"
        case .density:    return "cloud.fill"
        case .efficiency: return "chart.line.uptrend.xyaxis"
        }
    }
    var color: Color {
        switch self {
        case .drag:       return AeroTheme.statusError
        case .fuelRate:   return AeroTheme.statusWarning
        case .density:    return AeroTheme.skyBlue
        case .efficiency: return AeroTheme.statusSuccess
        }
    }
    var formula: String {
        switch self {
        case .drag:       return "F = Cd × ½ρv² × A"
        case .fuelRate:   return "Burn ∝ ThrustPhase × Engines"
        case .density:    return "ρ = ρ₀ × e^(−h / 8500)"
        case .efficiency: return "η = f(speed, drag, phase)"
        }
    }
    var explanation: String {
        switch self {
        case .drag:
            return "Aerodynamic drag increases with the square of velocity and decreases with altitude as air thins. Your aircraft's drag coefficient (Cd) determines how streamlined it is."
        case .fuelRate:
            return "Fuel consumption scales with the number of engines and thrust phase. Takeoff demands maximum thrust; cruise is most efficient. Heavier aircraft burn more fuel."
        case .density:
            return "Air density decreases exponentially with altitude. Thinner air at cruise altitude reduces drag but also reduces engine efficiency — a careful balance."
        case .efficiency:
            return "Overall efficiency rewards flying close to the aircraft's optimal cruise speed and maintaining level flight. Climbs and descents incur efficiency penalties."
        }
    }
}

#Preview {
    FlightVisualizerView()
}
