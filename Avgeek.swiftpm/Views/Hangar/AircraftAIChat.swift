import SwiftUI

// MARK: - Aircraft AI Chat

// Floating chat panel that lets the user ask the on-device model questions about the selected aircraft
struct AircraftAIChat: View {
    let aircraft: Aircraft
    var onDismiss: (() -> Void)? = nil

    @State private var question      = ""
    @State private var answer        = ""
    @State private var isLoading     = false
    @State private var hasAsked      = false
    @State private var chatError     : ChatError? = nil
    @State private var lastQuestion  = ""
    @FocusState private var focused: Bool

    // True when the model returned an off-topic error
    private var isOffTopic: Bool {
        if case .offTopic = chatError { return true }
        return false
    }
    // True when the model failed to generate any response
    private var isModelFailure: Bool {
        if case .modelFailure = chatError { return true }
        return false
    }

    // Pre-written question chips shown before the user has typed anything
    private var suggestions: [String] {
        [
            "What is the max takeoff weight?",
            "What is the max speed?",
            "What makes this engine special?",
            "How does it compare to rivals?",
            "What is the fuel capacity?",
            "Any interesting facts?"
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AeroTheme.accentIndigo.opacity(0.3))
                        .frame(width: 36, height: 36)
                        .blur(radius: 6)

                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [AeroTheme.accentIndigo.opacity(0.45), AeroTheme.deepViolet.opacity(0.28)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(AeroTheme.accentIndigo.opacity(0.55), lineWidth: 1)
                        )

                    Image(systemName: "questionmark.message.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Ask AI")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Powered by on-device model")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AeroTheme.accentIndigo.opacity(0.75))
                }

                Spacer()

                Button {
                    onDismiss?()
                } label: {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay(Circle().fill(Color.white.opacity(0.08)))
                            .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1))
                            .frame(width: 32, height: 32)
                            .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
                        Image(systemName: "xmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white.opacity(0.80))
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close AI chat")
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 14)

            LinearGradient(
                colors: [AeroTheme.accentIndigo.opacity(0.7), AeroTheme.deepViolet.opacity(0.3), Color.clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 1)
            .padding(.horizontal, 20)

            Group {
                if isLoading {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AeroTheme.accentIndigo.opacity(0.2))
                                .frame(width: 32, height: 32)
                            Circle()
                                .stroke(AeroTheme.accentIndigo.opacity(0.45), lineWidth: 1)
                                .frame(width: 32, height: 32)
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: AeroTheme.accentIndigo))
                                .scaleEffect(0.75)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Thinking…")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)
                            Text("Generating a response")
                                .font(.caption)
                                .foregroundStyle(AeroTheme.accentIndigo.opacity(0.7))
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [AeroTheme.accentIndigo.opacity(0.18), AeroTheme.deepViolet.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(AeroTheme.accentIndigo.opacity(0.45), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))

                } else if isModelFailure {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AeroTheme.statusError.opacity(0.85))
                                .accessibilityHidden(true)
                            Text("RESPONSE FAILED")
                                .font(.caption2.weight(.heavy))
                                .tracking(1.2)
                                .foregroundStyle(AeroTheme.statusError.opacity(0.85))
                            Spacer()
                        }

                        Text("The on-device model couldn't generate a response. This can happen if the model is busy or unavailable.")
                            .font(.subheadline)
                            .lineSpacing(5)
                            .foregroundStyle(.white.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            Task { @MainActor in await retryQuestion() }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.caption.weight(.bold))
                                    .accessibilityHidden(true)
                                Text("Try Again")
                                    .font(.caption.weight(.bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(AeroTheme.statusError.opacity(0.25))
                                    .overlay(Capsule().stroke(AeroTheme.statusError.opacity(0.55), lineWidth: 1))
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Try again")
                        .accessibilityHint("Resends your last question to the AI")
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [AeroTheme.statusError.opacity(0.14), AeroTheme.statusError.opacity(0.06)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(AeroTheme.statusError.opacity(0.40), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Response failed. The on-device model couldn't generate a response. Tap Try Again to retry.")

                } else if !answer.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AeroTheme.accentIndigo)
                            Text("AI RESPONSE")
                                .font(.caption2.weight(.heavy))
                                .tracking(1.2)
                                .foregroundStyle(AeroTheme.accentIndigo.opacity(0.85))
                            Spacer()

                        }

                        ScrollView(showsIndicators: true) {
                            Text(answer)
                                .font(.subheadline)
                                .lineSpacing(6)
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: focused ? 80 : 200)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [AeroTheme.accentIndigo.opacity(0.2), AeroTheme.deepViolet.opacity(0.12)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        LinearGradient(
                                            colors: [AeroTheme.accentIndigo.opacity(0.6), AeroTheme.deepViolet.opacity(0.25)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                            .shadow(color: AeroTheme.accentIndigo.opacity(0.2), radius: 14, x: 0, y: 4)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .animation(.easeInOut(duration: 0.25), value: focused)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .animation(.easeInOut(duration: 0.3), value: isLoading)
            .animation(.easeInOut(duration: 0.3), value: answer)
            .animation(.easeInOut(duration: 0.3), value: chatError != nil)

            Spacer(minLength: 12)

            if !hasAsked {
                VStack(alignment: .leading, spacing: 8) {
                    Text("SUGGESTED")
                        .font(.caption2.weight(.heavy))
                        .tracking(1.5)
                        .foregroundStyle(AeroTheme.accentIndigo.opacity(0.7))
                        .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(suggestions, id: \.self) { chip in
                                Button {
                                    question = chip
                                    Task { @MainActor in await sendQuestion() }
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "sparkle")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(AeroTheme.accentIndigo)
                                            .accessibilityHidden(true)
                                        Text(chip)
                                            .font(.caption.weight(.medium))
                                            .foregroundStyle(.white.opacity(0.82))
                                    }
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(AeroTheme.accentIndigo.opacity(0.15))
                                            .overlay(
                                                Capsule().stroke(AeroTheme.accentIndigo.opacity(0.45), lineWidth: 1)
                                            )
                                    )
                                }
                                .accessibilityLabel("Suggested question: \(chip)")
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 12)
            }

            LinearGradient(
                colors: [Color.clear, AeroTheme.accentIndigo.opacity(0.35), Color.clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 1)
            .padding(.horizontal, 20)

            HStack(spacing: 10) {
                TextField("Ask anything about \(aircraft.name)…", text: $question,
                          prompt: Text("Ask anything about \(aircraft.name)…")
                              .foregroundStyle(AeroTheme.textPlaceholder))
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .focused($focused)
                    .submitLabel(.send)
                    .onSubmit { Task { @MainActor in await sendQuestion() } }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(AeroTheme.accentIndigo.opacity(focused ? 0.14 : 0.07))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        focused ? AeroTheme.accentIndigo.opacity(0.75) : AeroTheme.accentIndigo.opacity(0.22),
                                        lineWidth: 1
                                    )
                            )
                    )
                    .animation(.easeInOut(duration: 0.2), value: focused)

                Button {
                    Task { @MainActor in await sendQuestion() }
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44, height: 44)
                            .shadow(color: AeroTheme.accentIndigo.opacity(0.6), radius: 12, y: 4)
                        Image(systemName: isLoading ? "ellipsis" : "arrow.up")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                    }
                }
                .disabled(question.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
                .opacity(question.trimmingCharacters(in: .whitespaces).isEmpty ? 0.35 : 1)
                .animation(.easeInOut(duration: 0.2), value: question.isEmpty)
                .accessibilityLabel(isLoading ? "Generating response" : "Send question")
                .accessibilityHint(question.isEmpty ? "Type a question first" : "Sends your question to the AI")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(minHeight: 280)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AeroTheme.bgMedium.opacity(0.82))
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AeroTheme.accentIndigo.opacity(0.05))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [AeroTheme.accentIndigo.opacity(0.5), Color.white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: 8)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Send / Retry Logic

    // Trims whitespace, calls the model, and updates answer or chatError on return
    @MainActor
    private func sendQuestion() async {
        let q = question.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return }
        focused      = false
        isLoading    = true
        chatError    = nil
        hasAsked     = true
        answer       = ""
        lastQuestion = q

        switch await FoundationModelService.ask(q, about: aircraft) {
        case .success(let text):
            answer    = text
            chatError = nil
        case .failure(let error):
            answer    = ""
            chatError = error
        }

        isLoading = false
        question  = ""
    }

    // Resends the last question — used by the Try Again button on model failure
    @MainActor
    private func retryQuestion() async {
        guard !lastQuestion.isEmpty else { return }
        isLoading = true
        chatError = nil
        answer    = ""

        switch await FoundationModelService.ask(lastQuestion, about: aircraft) {
        case .success(let text):
            answer    = text
            chatError = nil
        case .failure(let error):
            answer    = ""
            chatError = error
        }

        isLoading = false
    }
}

#Preview {
    ScrollView {
        AircraftAIChat(aircraft: Aircraft(
            name: "Boeing 737-800",
            manufacturer: "Boeing",
            model: "737-800",
            description: "The most popular narrow-body jet airliner in the world.",
            engineType: "Turbofan",
            maxSpeed: "Mach 0.82",
            cruiseSpeed: "842 km/h",
            range: "5,765 km",
            serviceCeiling: "41,000 ft",
            climbRate: "2,500 ft/min",
            length: "39.5 m",
            wingspan: "35.8 m",
            height: "12.5 m",
            wingArea: "125.0 m²",
            emptyWeight: "41,413 kg",
            maxTakeoffWeight: "79,016 kg",
            maxLandingWeight: "66,361 kg",
            maxPayload: "20,900 kg",
            passengerCapacity: "162–189",
            fuelCapacity: 26022,
            cargoVolume: "45.1 m³",
            engineModel: "CFM56-7B",
            engineCount: 2,
            thrustPerEngine: "107 kN",
            firstFlight: "July 31, 1998",
            productionYears: "1998–present",
            unitsProduced: "4,900+",
            cruiseAltitude: "35,000 ft"
        ), onDismiss: {})
        .padding()
    }
    .preferredColorScheme(.dark)
    .background(AeroTheme.bgDark)
}
