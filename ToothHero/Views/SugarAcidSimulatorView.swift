import SwiftUI

/// Interactive pediatric Stephan-Curve (Sugar -> Bacteria -> Acid -> Enamel Demineralization) Simulator.
/// Demonstrates real cariology principles: critical pH 5.5 (enamel) vs 4.5 (fluorapatite shield!).
struct SugarAcidSimulatorView: View {
    @State private var oralPH: Double = 7.0
    @State private var fluorideArmorActive: Bool = false
    @State private var bacteriaActivity: Double = 0.15
    @State private var statusKey: String = "sim.status.neutral"
    @State private var historyPH: [Double] = [7.0, 7.0, 7.0, 7.0, 7.0, 7.0, 7.0, 7.0]

    private var criticalPH: Double {
        fluorideArmorActive ? 4.5 : 5.5
    }

    private var isDemineralizing: Bool {
        oralPH < criticalPH
    }

    var body: some View {
        VStack(spacing: 16) {
            // Visual Tooth + Bacteria + pH Gauge Card
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.tr("sim.ph_title"))
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(String(format: "pH %.1f", oralPH))
                                .font(.title2.bold())
                                .monospacedDigit()
                                .foregroundStyle(isDemineralizing ? Color.red : Color(red: 0.14, green: 0.64, blue: 0.50))
                            Text(L10n.format("sim.critical_badge", String(format: "%.1f", criticalPH)))
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background((isDemineralizing ? Color.red : Color.teal).opacity(0.14), in: Capsule())
                                .foregroundStyle(isDemineralizing ? .red : .teal)
                        }
                    }
                    Spacer()
                    if fluorideArmorActive {
                        Label(L10n.tr("sim.armor_on"), systemImage: "shield.lefthalf.filled")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.12, green: 0.72, blue: 0.60), in: Capsule())
                    }
                }

                // Live cartoon enamel surface + acid-producing bacteria + Stephan curve sparkline
                Canvas { ctx, size in
                    drawSimCanvas(ctx: &ctx, size: size)
                }
                .frame(height: 150)

                Text(L10n.tr(statusKey))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(isDemineralizing ? Color(red: 0.78, green: 0.18, blue: 0.22) : Color(red: 0.20, green: 0.30, blue: 0.40))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background((isDemineralizing ? Color.red : Color.teal).opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)

            // Food buttons
            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.tr("sim.feed_prompt"))
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(red: 0.16, green: 0.24, blue: 0.34))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(FoodChallengeItem.allCases) { item in
                        Button {
                            feed(item)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: item.symbol)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(item.tint, in: Circle())
                                Text(L10n.tr(item.nameKey))
                                    .font(.subheadline.bold())
                                    .foregroundStyle(Color(red: 0.16, green: 0.24, blue: 0.34))
                                Spacer()
                            }
                            .padding(10)
                            .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Protection buttons: Brush & Fluoride Shield
            HStack(spacing: 12) {
                Button {
                    brushClean()
                } label: {
                    Label(L10n.tr("sim.action_brush"), systemImage: "sparkles")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color(red: 0.14, green: 0.66, blue: 0.80), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button {
                    toggleFluoride()
                } label: {
                    Label(
                        L10n.tr(fluorideArmorActive ? "sim.action_armor_active" : "sim.action_fluoride"),
                        systemImage: "shield.lefthalf.filled"
                    )
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Color(red: 0.12, green: 0.71, blue: 0.58), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    private func feed(_ item: FoodChallengeItem) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            let damp = (item.pHDelta < 0 && fluorideArmorActive) ? 0.62 : 1.0
            oralPH = max(4.0, min(7.2, oralPH + item.pHDelta * damp))
            if item.pHDelta < -1.0 {
                bacteriaActivity = min(1.0, bacteriaActivity + 0.45)
                statusKey = isDemineralizing ? "sim.status.acid_attack" : "sim.status.armor_protected"
                SoundEffectsEngine.shared.playGentleOops()
            } else if item == .apple {
                bacteriaActivity = max(0.2, bacteriaActivity - 0.1)
                statusKey = "sim.status.crunchy_snack"
                SoundEffectsEngine.shared.playBubble()
            } else {
                bacteriaActivity = max(0.15, bacteriaActivity - 0.3)
                statusKey = "sim.status.water_rinse"
                SoundEffectsEngine.shared.playSparkle()
            }
            pushHistory(oralPH)
        }
    }

    private func brushClean() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            oralPH = 7.0
            bacteriaActivity = 0.08
            statusKey = "sim.status.brushed"
            pushHistory(oralPH)
        }
        SoundEffectsEngine.shared.playCuringDing()
    }

    private func toggleFluoride() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            fluorideArmorActive.toggle()
            statusKey = fluorideArmorActive ? "sim.status.fluoride_on" : "sim.status.neutral"
            if fluorideArmorActive {
                oralPH = min(7.1, oralPH + 0.5)
                pushHistory(oralPH)
            }
        }
        SoundEffectsEngine.shared.playSparkle()
    }

    private func pushHistory(_ value: Double) {
        historyPH.append(value)
        if historyPH.count > 12 {
            historyPH.removeFirst()
        }
    }

    private func drawSimCanvas(ctx: inout GraphicsContext, size: CGSize) {
        // Left: Friendly Tooth Shield Illustration
        let toothW: CGFloat = 92
        let toothH: CGFloat = 98
        let toothRect = CGRect(x: 16, y: 24, width: toothW, height: toothH)
        let toothPath = Path(roundedRect: toothRect, cornerRadius: 24)

        let toothColor: Color = isDemineralizing
            ? Color(red: 1.0, green: 0.93, blue: 0.88)
            : Color(red: 0.97, green: 0.99, blue: 1.0)
        ctx.fill(toothPath, with: .color(toothColor))
        ctx.stroke(
            toothPath,
            with: .color(fluorideArmorActive ? Color(red: 0.12, green: 0.78, blue: 0.68) : (isDemineralizing ? .red : Color(red: 0.72, green: 0.84, blue: 0.94))),
            lineWidth: fluorideArmorActive ? 4.5 : 2.5
        )

        // Cute eyes on the tooth
        let eyeY = toothRect.minY + 42
        ctx.fill(Path(ellipseIn: CGRect(x: toothRect.midX - 18, y: eyeY, width: 7, height: 7)), with: .color(Color(red: 0.18, green: 0.24, blue: 0.34)))
        ctx.fill(Path(ellipseIn: CGRect(x: toothRect.midX + 11, y: eyeY, width: 7, height: 7)), with: .color(Color(red: 0.18, green: 0.24, blue: 0.34)))

        // Cute smile or worried mouth on tooth
        var mouth = Path()
        if isDemineralizing {
            mouth.move(to: CGPoint(x: toothRect.midX - 12, y: eyeY + 26))
            mouth.addQuadCurve(to: CGPoint(x: toothRect.midX + 12, y: eyeY + 26), control: CGPoint(x: toothRect.midX, y: eyeY + 14))
        } else {
            mouth.move(to: CGPoint(x: toothRect.midX - 13, y: eyeY + 20))
            mouth.addQuadCurve(to: CGPoint(x: toothRect.midX + 13, y: eyeY + 20), control: CGPoint(x: toothRect.midX, y: eyeY + 34))
        }
        ctx.stroke(mouth, with: .color(Color(red: 0.20, green: 0.26, blue: 0.36)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))

        // Acid bacteria bubbles hovering around tooth when active
        let bugCount = Int(round(bacteriaActivity * 6))
        for i in 0..<bugCount {
            let bx = toothRect.maxX - 12 + CGFloat((i % 3) * 14 - 8)
            let by = toothRect.minY + 10 + CGFloat(i * 15)
            ctx.fill(Path(ellipseIn: CGRect(x: bx, y: by, width: 12, height: 12)), with: .color(Color(red: 0.94, green: 0.34, blue: 0.56).opacity(0.85)))
        }

        // Right: Live Stephan pH Curve chart
        let chartRect = CGRect(x: toothRect.maxX + 26, y: 14, width: max(80, size.width - toothRect.maxX - 36), height: size.height - 28)
        ctx.fill(Path(roundedRect: chartRect, cornerRadius: 14), with: .color(Color(red: 0.95, green: 0.98, blue: 1.0)))

        func yForPH(_ ph: Double) -> CGFloat {
            let clamped = max(4.0, min(7.5, ph))
            let norm = (clamped - 4.0) / 3.5
            return chartRect.maxY - 12 - CGFloat(norm) * (chartRect.height - 24)
        }

        // Critical pH dashed threshold line
        let critY = yForPH(criticalPH)
        var critLine = Path()
        critLine.move(to: CGPoint(x: chartRect.minX + 8, y: critY))
        critLine.addLine(to: CGPoint(x: chartRect.maxX - 8, y: critY))
        ctx.stroke(critLine, with: .color(Color.red.opacity(0.65)), style: StrokeStyle(lineWidth: 1.6, dash: [5, 4]))

        // Stephan curve line
        if historyPH.count >= 2 {
            var line = Path()
            let stepX = (chartRect.width - 20) / CGFloat(max(1, historyPH.count - 1))
            for (i, val) in historyPH.enumerated() {
                let pt = CGPoint(x: chartRect.minX + 10 + CGFloat(i) * stepX, y: yForPH(val))
                if i == 0 { line.move(to: pt) } else { line.addLine(to: pt) }
            }
            ctx.stroke(
                line,
                with: .color(isDemineralizing ? .red : Color(red: 0.14, green: 0.62, blue: 0.86)),
                style: StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round)
            )
            if let last = historyPH.last {
                let lastPt = CGPoint(x: chartRect.minX + 10 + CGFloat(historyPH.count - 1) * stepX, y: yForPH(last))
                ctx.fill(Path(ellipseIn: CGRect(x: lastPt.x - 5, y: lastPt.y - 5, width: 10, height: 10)), with: .color(isDemineralizing ? .red : .teal))
            }
        }
    }
}
