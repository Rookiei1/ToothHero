import SwiftUI

/// Guided 2-minute pediatric brushing companion.
/// Divides brushing scientifically into 4 quadrants × 30 seconds with visual arch highlighting,
/// gentle sound/haptic quadrant-switch cues, and daily session tracking.
struct BrushTimerView: View {
    @ObservedObject var progressStore: ProgressStore

    private let totalSeconds = 120
    @State private var remainingSeconds = 120
    @State private var isRunning = false
    @State private var didJustFinish = false
    @State private var timerTask: Task<Void, Never>?

    private var elapsedSeconds: Int { totalSeconds - remainingSeconds }

    /// 0: Upper Left, 1: Upper Right, 2: Lower Left, 3: Lower Right
    private var activeQuadrant: Int {
        min(3, elapsedSeconds / 30)
    }

    private var quadrantTitleKey: String {
        switch activeQuadrant {
        case 0: return "brush.quad.upper_left"
        case 1: return "brush.quad.upper_right"
        case 2: return "brush.quad.lower_left"
        default: return "brush.quad.lower_right"
        }
    }

    private var progress: Double {
        Double(elapsedSeconds) / Double(totalSeconds)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header card with brushing count & dino cheerleader
                HStack(spacing: 14) {
                    AnimalCharacterView(
                        species: .bunny,
                        mood: didJustFinish ? .sparkling : (isRunning ? .tickled : .curious),
                        size: 76
                    )
                    VStack(alignment: .leading, spacing: 5) {
                        Text(L10n.tr("brush.header_title"))
                            .font(.headline.bold())
                            .foregroundStyle(Color(red: 0.14, green: 0.22, blue: 0.32))
                        Text(L10n.tr(didJustFinish ? "brush.done_banner" : (isRunning ? quadrantTitleKey : "brush.ready_subtitle")))
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(isRunning ? Color(red: 0.10, green: 0.56, blue: 0.72) : .secondary)
                        Label(
                            L10n.format("brush.sessions_fmt", progressStore.brushingSessionsCount),
                            systemImage: "sparkles"
                        )
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.88, green: 0.54, blue: 0.08))
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
                .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 8, y: 3)

                // Visual 4-Quadrant Pediatric Arch Guide
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color(red: 0.94, green: 0.98, blue: 1.0))

                        Canvas { ctx, size in
                            drawQuadrantArch(ctx: &ctx, size: size)
                        }
                        .frame(height: 196)
                    }
                    .frame(height: 204)

                    // Big playful countdown clock & progress ring bar
                    Text(timeString(remainingSeconds))
                        .font(.system(size: 48, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(didJustFinish ? Color.green : Color(red: 0.12, green: 0.56, blue: 0.76))

                    ProgressView(value: progress)
                        .tint(didJustFinish ? .green : Color(red: 0.14, green: 0.66, blue: 0.78))
                        .padding(.horizontal, 12)

                    // 4 Quadrant mini pills
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { q in
                            let done = elapsedSeconds >= (q + 1) * 30
                            let current = isRunning && activeQuadrant == q && !didJustFinish
                            Text("\(q + 1)")
                                .font(.caption.bold())
                                .foregroundStyle(done || current ? .white : .secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(
                                    done ? Color.green : (current ? Color(red: 0.14, green: 0.64, blue: 0.80) : Color.gray.opacity(0.14)),
                                    in: Capsule()
                                )
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .padding(16)
                .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 8, y: 3)

                // Start / Pause & Reset controls
                HStack(spacing: 12) {
                    Button {
                        if isRunning {
                            pauseTimer()
                        } else {
                            startTimer()
                        }
                    } label: {
                        Label(
                            L10n.tr(isRunning ? "brush.pause" : (didJustFinish ? "brush.again" : "brush.start")),
                            systemImage: isRunning ? "pause.fill" : "play.fill"
                        )
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            isRunning ? Color.orange : Color(red: 0.12, green: 0.66, blue: 0.62),
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                    }

                    Button {
                        resetTimer()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.headline.bold())
                            .foregroundStyle(Color(red: 0.18, green: 0.28, blue: 0.38))
                            .frame(width: 54, height: 52)
                            .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                    }
                    .accessibilityLabel(L10n.tr("brush.reset"))
                }

                // Kid-friendly circular brushing technique reminder
                VStack(alignment: .leading, spacing: 6) {
                    Label(L10n.tr("brush.science_tip_title"), systemImage: "lightbulb.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.orange)
                    Text(L10n.tr("brush.science_tip_body"))
                        .font(.footnote)
                        .foregroundStyle(Color(red: 0.22, green: 0.30, blue: 0.40))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 1.0, green: 0.97, blue: 0.89), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.93, green: 0.98, blue: 1.0), Color(red: 1.0, green: 0.98, blue: 0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle(L10n.tr("tab.brush"))
        .onDisappear {
            pauseTimer()
        }
    }

    private func startTimer() {
        if remainingSeconds <= 0 {
            remainingSeconds = totalSeconds
            didJustFinish = false
        }
        isRunning = true
        SoundEffectsEngine.shared.playBubble()
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled && remainingSeconds > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { break }
                let prevQuad = activeQuadrant
                remainingSeconds -= 1
                if remainingSeconds == 0 {
                    isRunning = false
                    didJustFinish = true
                    progressStore.recordBrushingSession()
                    SoundEffectsEngine.shared.playVictory()
                } else if activeQuadrant != prevQuad {
                    SoundEffectsEngine.shared.playCuringDing()
                }
            }
        }
    }

    private func pauseTimer() {
        isRunning = false
        timerTask?.cancel()
        timerTask = nil
    }

    private func resetTimer() {
        pauseTimer()
        remainingSeconds = totalSeconds
        didJustFinish = false
    }

    private func timeString(_ sec: Int) -> String {
        String(format: "%d:%02d", sec / 60, sec % 60)
    }

    private func drawQuadrantArch(ctx: inout GraphicsContext, size: CGSize) {
        let padX: CGFloat = 24
        let usableW = max(120, size.width - padX * 2)
        let teethPerArch = 10
        let gap: CGFloat = 4
        let toothW = (usableW - gap * CGFloat(teethPerArch - 1)) / CGFloat(teethPerArch)
        let toothH: CGFloat = 42

        // Friendly mouth frame
        let frameRect = CGRect(x: 12, y: 12, width: size.width - 24, height: size.height - 24)
        ctx.fill(Path(roundedRect: frameRect, cornerRadius: 36), with: .color(Color(red: 0.98, green: 0.72, blue: 0.78).opacity(0.45)))

        for isUpper in [true, false] {
            for i in 0..<teethPerArch {
                let quad: Int
                if isUpper {
                    quad = i < 5 ? 0 : 1
                } else {
                    quad = i < 5 ? 2 : 3
                }
                let isActive = isRunning && activeQuadrant == quad && !didJustFinish
                let isDone = didJustFinish || elapsedSeconds >= (quad + 1) * 30

                let x = padX + CGFloat(i) * (toothW + gap)
                let norm = (Double(i) - 4.5) / 4.5
                let curve = CGFloat(norm * norm) * 14
                let y = isUpper ? (28 + curve) : (size.height - 28 - toothH - curve)
                let rect = CGRect(x: x, y: y, width: toothW, height: toothH)
                let path = Path(roundedRect: rect, cornerRadius: 8)

                let fill: Color
                if isDone {
                    fill = Color(red: 0.84, green: 0.99, blue: 0.94)
                } else if isActive {
                    fill = Color(red: 0.82, green: 0.95, blue: 1.0)
                } else {
                    fill = .white
                }

                ctx.fill(path, with: .color(fill))
                ctx.stroke(
                    path,
                    with: .color(isActive ? Color(red: 0.10, green: 0.62, blue: 0.88) : (isDone ? Color.green : Color.gray.opacity(0.28))),
                    lineWidth: isActive ? 2.8 : 1.3
                )
            }
        }

        // Subtle quadrant divider crosshairs
        var cross = Path()
        cross.move(to: CGPoint(x: size.width * 0.5, y: 20))
        cross.addLine(to: CGPoint(x: size.width * 0.5, y: size.height - 20))
        cross.move(to: CGPoint(x: 24, y: size.height * 0.5))
        cross.addLine(to: CGPoint(x: size.width - 24, y: size.height * 0.5))
        ctx.stroke(cross, with: .color(Color.gray.opacity(0.20)), style: StrokeStyle(lineWidth: 1.2, dash: [4, 4]))
    }
}
