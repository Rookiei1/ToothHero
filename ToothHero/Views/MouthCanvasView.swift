import SwiftUI

/// Tactile 3D-feel anatomical pediatric mouth canvas.
/// Renders plush outer lips, scalloped glossy gingiva, anatomically contoured pediatric teeth
/// (incisors, canines, multi-cusp molars), organic biofilm/tartar/cavity pathology layers,
/// volumetric LED curing beam, ultrasonic shockwaves, X-ray lens, and glossy particle FX.
struct MouthCanvasView: View {
    @ObservedObject var engine: ClinicSessionEngine
    @State private var lastTick: Date = Date()

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let rects = computeToothRects(in: size)

            TimelineView(.animation) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    Canvas { ctx, canvasSize in
                        drawMouthBackdrop(ctx: &ctx, size: canvasSize)
                        drawGingiva(ctx: &ctx, size: canvasSize, rects: rects)

                        for (idx, tooth) in engine.teeth.enumerated() {
                            guard idx < rects.count else { continue }
                            drawTooth(
                                ctx: &ctx,
                                tooth: tooth,
                                rect: rects[idx],
                                now: now
                            )
                        }

                        drawParticles(ctx: &ctx)

                        if let pointer = engine.activePointer, engine.isPointerDown {
                            drawActiveToolFX(ctx: &ctx, pointer: pointer, rects: rects, now: now)
                        }

                        // Bright sparkling radial flash when curing light finishes hardening resin/sealant
                        if let flashPt = engine.lastCureFlashPoint {
                            let elapsed = now - engine.lastCureFlashAt
                            if elapsed >= 0 && elapsed < 0.55 {
                                drawCureFlashBurst(ctx: &ctx, at: flashPt, progress: elapsed / 0.55)
                            }
                        }
                    }
                    .onChange(of: timeline.date) { _, newDate in
                        let dt = newDate.timeIntervalSince(lastTick)
                        lastTick = newDate
                        engine.tickParticles(dt: dt)
                        if engine.isPointerDown, let pt = engine.activePointer {
                            applyPointer(pt, in: rects, dt: min(0.05, max(0.012, dt)))
                        }
                    }

                    // Floating gentle tool badge above finger when dragging
                    if let pointer = engine.activePointer, engine.isPointerDown {
                        toolCursorOverlay(at: pointer, in: size)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let pt = value.location
                            engine.activePointer = pt
                            engine.isPointerDown = true
                            applyPointer(pt, in: rects, dt: 0.032)
                        }
                        .onEnded { _ in
                            engine.isPointerDown = false
                            engine.activePointer = nil
                            engine.curingCharge = 0
                            engine.highlightToothID = nil
                        }
                )
            }
        }
    }

    // MARK: - Tooth Geometry Layout (Arched Pediatric Dentition)

    private func computeToothRects(in size: CGSize) -> [CGRect] {
        let upperTeeth = engine.teeth.filter { $0.arch == .upper }
        let lowerTeeth = engine.teeth.filter { $0.arch == .lower }

        let horizontalPad = max(16, size.width * 0.058)
        let usableWidth = max(120, size.width - horizontalPad * 2)

        func archRects(for list: [ToothState], isUpper: Bool) -> [String: CGRect] {
            let totalWeight = list.reduce(CGFloat(0)) { $0 + $1.kind.widthFactor }
            let spacing: CGFloat = 2.4
            let netWidth = max(60, usableWidth - spacing * CGFloat(max(0, list.count - 1)))
            let unitW = netWidth / max(1, totalWeight)
            let baseH = min(size.height * 0.235, max(35, unitW * 1.50))

            var cursorX = horizontalPad
            var map: [String: CGRect] = [:]
            let midIndex = Double(max(1, list.count - 1)) / 2.0

            for (i, tooth) in list.enumerated() {
                let tw = unitW * tooth.kind.widthFactor
                let th = baseH * tooth.kind.heightFactor
                // Natural pediatric dental arch curve
                let norm = (Double(i) - midIndex) / max(1.0, midIndex)
                let archCurve = CGFloat(norm * norm) * min(22, size.height * 0.072)
                let y: CGFloat
                if isUpper {
                    y = size.height * 0.205 + archCurve
                } else {
                    y = size.height * 0.795 - th - archCurve
                }
                map[tooth.id] = CGRect(x: cursorX, y: y, width: tw, height: th)
                cursorX += tw + spacing
            }
            return map
        }

        let upperMap = archRects(for: upperTeeth, isUpper: true)
        let lowerMap = archRects(for: lowerTeeth, isUpper: false)

        return engine.teeth.map { tooth in
            upperMap[tooth.id] ?? lowerMap[tooth.id] ?? .zero
        }
    }

    private func applyPointer(_ point: CGPoint, in rects: [CGRect], dt: Double) {
        let hitRadius: CGFloat = (engine.selectedTool == .xrayScanner || engine.selectedTool == .electricBrush) ? 24 : 14
        var closestIdx: Int?
        var bestDist = CGFloat.greatestFiniteMagnitude

        for (idx, rect) in rects.enumerated() {
            let expanded = rect.insetBy(dx: -hitRadius * 0.45, dy: -hitRadius * 0.65)
            if expanded.contains(point) {
                let dx = rect.midX - point.x
                let dy = rect.midY - point.y
                let dist = hypot(dx, dy)
                if dist < bestDist {
                    bestDist = dist
                    closestIdx = idx
                }
            }
        }

        if let idx = closestIdx {
            engine.applyTool(toToothIndex: idx, at: point, deltaTime: dt)
        }
    }

    // MARK: - Rich 3D-Feel Mouth Cavity, Outer Lips, Uvula & Glossy Scalloped Gingiva

    private func drawMouthBackdrop(ctx: inout GraphicsContext, size: CGSize) {
        let cornerOuter = min(size.width, size.height) * 0.30
        let outerRect = CGRect(x: 4, y: 6, width: size.width - 8, height: size.height - 12)
        let outerPath = Path(roundedRect: outerRect, cornerRadius: cornerOuter)

        // Soft outer shadow grounding the plush lips
        ctx.drawLayer { layer in
            layer.addFilter(.shadow(color: Color(red: 0.56, green: 0.16, blue: 0.26).opacity(0.24), radius: 8, x: 0, y: 4))
            layer.fill(
                outerPath,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.99, green: 0.62, blue: 0.68),
                        Color(red: 0.94, green: 0.44, blue: 0.54),
                        Color(red: 0.98, green: 0.58, blue: 0.65),
                        Color(red: 0.86, green: 0.36, blue: 0.47)
                    ]),
                    startPoint: CGPoint(x: size.width * 0.5, y: outerRect.minY),
                    endPoint: CGPoint(x: size.width * 0.5, y: outerRect.maxY)
                )
            )
        }

        // Subtle sculpted specular lip gloss highlights on upper & lower lip crests
        var upperGloss = Path()
        upperGloss.move(to: CGPoint(x: size.width * 0.24, y: outerRect.minY + 5))
        upperGloss.addQuadCurve(
            to: CGPoint(x: size.width * 0.76, y: outerRect.minY + 5),
            control: CGPoint(x: size.width * 0.5, y: outerRect.minY + 1)
        )
        ctx.stroke(upperGloss, with: .color(Color.white.opacity(0.45)), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))

        var lowerGloss = Path()
        lowerGloss.move(to: CGPoint(x: size.width * 0.30, y: outerRect.maxY - 5))
        lowerGloss.addQuadCurve(
            to: CGPoint(x: size.width * 0.70, y: outerRect.maxY - 5),
            control: CGPoint(x: size.width * 0.5, y: outerRect.maxY - 1.5)
        )
        ctx.stroke(lowerGloss, with: .color(Color.white.opacity(0.36)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))

        // Inner deep warm oral cavity
        let innerRect = outerRect.insetBy(dx: 12, dy: 12)
        let innerPath = Path(roundedRect: innerRect, cornerRadius: cornerOuter * 0.84)
        ctx.fill(
            innerPath,
            with: .radialGradient(
                Gradient(colors: [
                    Color(red: 0.30, green: 0.07, blue: 0.14),
                    Color(red: 0.46, green: 0.13, blue: 0.21),
                    Color(red: 0.60, green: 0.20, blue: 0.30)
                ]),
                center: CGPoint(x: size.width * 0.5, y: size.height * 0.48),
                startRadius: size.width * 0.06,
                endRadius: size.width * 0.58
            )
        )

        // Subtle anatomical soft palate & friendly uvula silhouette in deep background
        ctx.drawLayer { layer in
            layer.clip(to: innerPath)

            let archW = size.width * 0.52
            let archH = size.height * 0.36
            let archRect = CGRect(x: (size.width - archW) * 0.5, y: size.height * 0.28, width: archW, height: archH)
            layer.fill(
                Path(ellipseIn: archRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.20, green: 0.04, blue: 0.10).opacity(0.85),
                        Color(red: 0.34, green: 0.08, blue: 0.16).opacity(0.0)
                    ]),
                    center: CGPoint(x: size.width * 0.5, y: size.height * 0.46),
                    startRadius: 8,
                    endRadius: archW * 0.52
                )
            )

            // Cute soft rounded uvula silhouette
            var uvula = Path()
            let ux = size.width * 0.5
            let uy = size.height * 0.39
            uvula.move(to: CGPoint(x: ux - 16, y: uy - 6))
            uvula.addQuadCurve(to: CGPoint(x: ux - 6, y: uy + 14), control: CGPoint(x: ux - 9, y: uy + 4))
            uvula.addQuadCurve(to: CGPoint(x: ux + 6, y: uy + 14), control: CGPoint(x: ux, y: uy + 24))
            uvula.addQuadCurve(to: CGPoint(x: ux + 16, y: uy - 6), control: CGPoint(x: ux + 9, y: uy + 4))
            uvula.closeSubpath()
            layer.fill(
                uvula,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.68, green: 0.24, blue: 0.35).opacity(0.60),
                        Color(red: 0.52, green: 0.16, blue: 0.26).opacity(0.75)
                    ]),
                    startPoint: CGPoint(x: ux, y: uy - 6),
                    endPoint: CGPoint(x: ux, y: uy + 20)
                )
            )

            // Plush 3D sculpted tongue resting in lower center
            let tongueW = size.width * 0.52
            let tongueH = size.height * 0.30
            let tongueRect = CGRect(
                x: (size.width - tongueW) * 0.5,
                y: size.height * 0.49 - tongueH * 0.24,
                width: tongueW,
                height: tongueH
            )
            layer.fill(
                Path(ellipseIn: tongueRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.98, green: 0.56, blue: 0.64),
                        Color(red: 0.90, green: 0.40, blue: 0.50),
                        Color(red: 0.68, green: 0.24, blue: 0.34)
                    ]),
                    center: CGPoint(x: size.width * 0.5, y: tongueRect.minY + tongueH * 0.32),
                    startRadius: 6,
                    endRadius: tongueW * 0.54
                )
            )

            // Subtle glossy tongue highlight & median sulcus groove
            let tGloss = CGRect(x: size.width * 0.5 - tongueW * 0.22, y: tongueRect.minY + 7, width: tongueW * 0.44, height: tongueH * 0.22)
            layer.fill(Path(ellipseIn: tGloss), with: .color(Color.white.opacity(0.18)))

            var groove = Path()
            groove.move(to: CGPoint(x: size.width * 0.5, y: tongueRect.minY + 8))
            groove.addLine(to: CGPoint(x: size.width * 0.5, y: tongueRect.maxY - 14))
            layer.stroke(groove, with: .color(Color(red: 0.66, green: 0.22, blue: 0.32).opacity(0.45)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }

        // Crisp subtle inner shadow ring around inner lip edge
        ctx.stroke(innerPath, with: .color(Color(red: 0.26, green: 0.06, blue: 0.12).opacity(0.32)), lineWidth: 2.2)
    }

    private func drawGingiva(ctx: inout GraphicsContext, size: CGSize, rects: [CGRect]) {
        let upperIndices = engine.teeth.indices.filter { engine.teeth[$0].arch == .upper && $0 < rects.count }
        let lowerIndices = engine.teeth.indices.filter { engine.teeth[$0].arch == .lower && $0 < rects.count }
        let upperRects = upperIndices.map { rects[$0] }
        let lowerRects = lowerIndices.map { rects[$0] }

        let clipRect = CGRect(x: 16, y: 18, width: size.width - 32, height: size.height - 36)
        let clipPath = Path(roundedRect: clipRect, cornerRadius: min(size.width, size.height) * 0.24)

        ctx.drawLayer { layer in
            layer.clip(to: clipPath)

            // Upper scalloped gingiva
            if !upperRects.isEmpty {
                let (gumPath, rimPath) = buildScallopedGumPaths(for: upperRects, isUpper: true, size: size)
                layer.fill(
                    gumPath,
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.90, green: 0.45, blue: 0.55),
                            Color(red: 0.98, green: 0.63, blue: 0.71),
                            Color(red: 0.99, green: 0.72, blue: 0.78)
                        ]),
                        startPoint: CGPoint(x: size.width * 0.5, y: 14),
                        endPoint: CGPoint(x: size.width * 0.5, y: size.height * 0.34)
                    )
                )
                // Glossy specular gumline highlight rim
                layer.stroke(rimPath, with: .color(Color.white.opacity(0.55)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }

            // Lower scalloped gingiva
            if !lowerRects.isEmpty {
                let (gumPath, rimPath) = buildScallopedGumPaths(for: lowerRects, isUpper: false, size: size)
                layer.fill(
                    gumPath,
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.99, green: 0.72, blue: 0.78),
                            Color(red: 0.98, green: 0.63, blue: 0.71),
                            Color(red: 0.90, green: 0.45, blue: 0.55)
                        ]),
                        startPoint: CGPoint(x: size.width * 0.5, y: size.height * 0.66),
                        endPoint: CGPoint(x: size.width * 0.5, y: size.height - 14)
                    )
                )
                // Glossy specular gumline highlight rim
                layer.stroke(rimPath, with: .color(Color.white.opacity(0.55)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
        }

        // Gingivitis redness halos hugging inflamed scalloped gum collars
        for (idx, tooth) in engine.teeth.enumerated() where tooth.gingivitis > 0.05 && idx < rects.count {
            let r = rects[idx]
            let gumY = tooth.arch == .upper ? r.minY - 10 : r.maxY - 6
            let inflRect = CGRect(x: r.minX - 4, y: gumY, width: r.width + 8, height: 16)
            ctx.fill(
                Path(ellipseIn: inflRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.94, green: 0.14, blue: 0.22).opacity(0.76 * tooth.gingivitis),
                        Color(red: 0.94, green: 0.14, blue: 0.22).opacity(0.0)
                    ]),
                    center: CGPoint(x: inflRect.midX, y: inflRect.midY),
                    startRadius: 2,
                    endRadius: inflRect.width * 0.55
                )
            )
        }
    }

    /// Builds a filled scalloped gum band and a matching specular highlight stroke along the tooth margins.
    private func buildScallopedGumPaths(for toothRects: [CGRect], isUpper: Bool, size: CGSize) -> (fill: Path, rim: Path) {
        let sorted = toothRects.sorted { $0.minX < $1.minX }
        let backY: CGFloat = isUpper ? 12 : size.height - 12
        let papillaDip: CGFloat = isUpper ? 11 : -11
        let archDip: CGFloat = isUpper ? -4 : 4

        var fill = Path()
        var rim = Path()

        guard let first = sorted.first, let last = sorted.last else {
            return (fill, rim)
        }

        let startEdgeY = (isUpper ? first.minY : first.maxY) + papillaDip * 0.7
        fill.move(to: CGPoint(x: 12, y: backY))
        fill.addLine(to: CGPoint(x: 12, y: startEdgeY))
        fill.addLine(to: CGPoint(x: first.minX - 2, y: startEdgeY))
        rim.move(to: CGPoint(x: first.minX - 2, y: startEdgeY - (isUpper ? 2 : -2)))

        for (i, rect) in sorted.enumerated() {
            let gumBaseY = isUpper ? rect.minY : rect.maxY
            let nextRightX: CGFloat = (i < sorted.count - 1)
                ? (rect.maxX + sorted[i + 1].minX) * 0.5
                : (rect.maxX + 2)
            let nextPapillaY: CGFloat = (i < sorted.count - 1)
                ? ((isUpper ? rect.minY : rect.maxY) + (isUpper ? sorted[i + 1].minY : sorted[i + 1].maxY)) * 0.5 + papillaDip
                : gumBaseY + papillaDip * 0.7

            let ctrlPt = CGPoint(x: rect.midX, y: gumBaseY + archDip)
            let endPt = CGPoint(x: nextRightX, y: nextPapillaY)
            fill.addQuadCurve(to: endPt, control: ctrlPt)

            let rimOffset: CGFloat = isUpper ? -2.2 : 2.2
            rim.addQuadCurve(
                to: CGPoint(x: endPt.x, y: endPt.y + rimOffset),
                control: CGPoint(x: ctrlPt.x, y: ctrlPt.y + rimOffset)
            )
        }

        fill.addLine(to: CGPoint(x: size.width - 12, y: (isUpper ? last.minY : last.maxY) + papillaDip * 0.7))
        fill.addLine(to: CGPoint(x: size.width - 12, y: backY))
        fill.closeSubpath()

        return (fill, rim)
    }

    // MARK: - Authentic Anatomical Tooth Crown Silhouettes & Pearlescent 3D Enamel

    private func anatomicalCrownPath(in rect: CGRect, kind: ToothKind, arch: ToothArch) -> Path {
        let minX = rect.minX
        let maxX = rect.maxX
        let midX = rect.midX
        let w = rect.width
        let h = rect.height

        let gumY = arch == .upper ? rect.minY : rect.maxY
        let biteY = arch == .upper ? rect.maxY : rect.minY
        let dir: CGFloat = arch == .upper ? 1.0 : -1.0 // +1 downward from gum to bite, -1 upward

        var p = Path()

        switch kind {
        case .centralIncisor, .lateralIncisor:
            // Gently tapered cervical neck widening toward a softly curved chisel biting edge
            let neckInset = w * 0.14
            let cornerDrop = h * 0.16
            p.move(to: CGPoint(x: minX + neckInset, y: gumY))
            p.addQuadCurve(
                to: CGPoint(x: maxX - neckInset, y: gumY),
                control: CGPoint(x: midX, y: gumY - dir * h * 0.08)
            )
            // Right flank flaring gently
            p.addCurve(
                to: CGPoint(x: maxX - w * 0.04, y: biteY - dir * cornerDrop),
                control1: CGPoint(x: maxX - w * 0.02, y: gumY + dir * h * 0.28),
                control2: CGPoint(x: maxX, y: biteY - dir * h * 0.35)
            )
            // Smooth incisal edge
            p.addQuadCurve(
                to: CGPoint(x: maxX - w * 0.22, y: biteY),
                control: CGPoint(x: maxX - w * 0.04, y: biteY)
            )
            p.addQuadCurve(
                to: CGPoint(x: minX + w * 0.22, y: biteY),
                control: CGPoint(x: midX, y: biteY + dir * h * 0.04)
            )
            p.addQuadCurve(
                to: CGPoint(x: minX + w * 0.04, y: biteY - dir * cornerDrop),
                control: CGPoint(x: minX + w * 0.04, y: biteY)
            )
            // Left flank returning to gum neck
            p.addCurve(
                to: CGPoint(x: minX + neckInset, y: gumY),
                control1: CGPoint(x: minX, y: biteY - dir * h * 0.35),
                control2: CGPoint(x: minX + w * 0.02, y: gumY + dir * h * 0.28)
            )
            p.closeSubpath()

        case .canine:
            // Distinctive cute rounded pointed cusp apex with sculpted shoulders
            let neckInset = w * 0.14
            p.move(to: CGPoint(x: minX + neckInset, y: gumY))
            p.addQuadCurve(
                to: CGPoint(x: maxX - neckInset, y: gumY),
                control: CGPoint(x: midX, y: gumY - dir * h * 0.08)
            )
            p.addCurve(
                to: CGPoint(x: maxX - w * 0.08, y: biteY - dir * h * 0.28),
                control1: CGPoint(x: maxX, y: gumY + dir * h * 0.30),
                control2: CGPoint(x: maxX, y: biteY - dir * h * 0.42)
            )
            // Rounded pointed canine apex
            p.addQuadCurve(
                to: CGPoint(x: midX, y: biteY + dir * h * 0.05),
                control: CGPoint(x: maxX - w * 0.20, y: biteY - dir * h * 0.04)
            )
            p.addQuadCurve(
                to: CGPoint(x: minX + w * 0.08, y: biteY - dir * h * 0.28),
                control: CGPoint(x: minX + w * 0.20, y: biteY - dir * h * 0.04)
            )
            p.addCurve(
                to: CGPoint(x: minX + neckInset, y: gumY),
                control1: CGPoint(x: minX, y: biteY - dir * h * 0.42),
                control2: CGPoint(x: minX, y: gumY + dir * h * 0.30)
            )
            p.closeSubpath()

        case .primaryMolar, .sixYearMolar:
            // Broad sturdy multi-cusp molar crown with two soft rounded cusps + central occlusal valley
            let neckInset = w * 0.11
            p.move(to: CGPoint(x: minX + neckInset, y: gumY))
            p.addQuadCurve(
                to: CGPoint(x: maxX - neckInset, y: gumY),
                control: CGPoint(x: midX, y: gumY - dir * h * 0.06)
            )
            p.addCurve(
                to: CGPoint(x: maxX - w * 0.04, y: biteY - dir * h * 0.22),
                control1: CGPoint(x: maxX + w * 0.02, y: gumY + dir * h * 0.28),
                control2: CGPoint(x: maxX + w * 0.02, y: biteY - dir * h * 0.40)
            )
            // Right molar cusp -> central valley -> left molar cusp
            p.addQuadCurve(
                to: CGPoint(x: maxX - w * 0.28, y: biteY + dir * h * 0.02),
                control: CGPoint(x: maxX - w * 0.06, y: biteY + dir * h * 0.03)
            )
            p.addQuadCurve(
                to: CGPoint(x: midX, y: biteY - dir * h * 0.09),
                control: CGPoint(x: midX + w * 0.12, y: biteY - dir * h * 0.01)
            )
            p.addQuadCurve(
                to: CGPoint(x: minX + w * 0.28, y: biteY + dir * h * 0.02),
                control: CGPoint(x: midX - w * 0.12, y: biteY - dir * h * 0.01)
            )
            p.addQuadCurve(
                to: CGPoint(x: minX + w * 0.04, y: biteY - dir * h * 0.22),
                control: CGPoint(x: minX + w * 0.06, y: biteY + dir * h * 0.03)
            )
            p.addCurve(
                to: CGPoint(x: minX + neckInset, y: gumY),
                control1: CGPoint(x: minX - w * 0.02, y: biteY - dir * h * 0.40),
                control2: CGPoint(x: minX - w * 0.02, y: gumY + dir * h * 0.28)
            )
            p.closeSubpath()
        }

        return p
    }

    private func drawTooth(ctx: inout GraphicsContext, tooth: ToothState, rect: CGRect, now: TimeInterval) {
        // If retained loose baby tooth was extracted, draw the gleaming new permanent tooth peeking out!
        if tooth.isLooseRetained && tooth.isExtracted {
            let peekH = rect.height * 0.50
            let peekY = tooth.arch == .upper ? rect.minY : rect.maxY - peekH
            let peekRect = CGRect(x: rect.minX + 2, y: peekY, width: rect.width - 4, height: peekH)
            let pPath = anatomicalCrownPath(in: peekRect, kind: tooth.kind, arch: tooth.arch)
            ctx.fill(
                pPath,
                with: .linearGradient(
                    Gradient(colors: [Color(red: 0.94, green: 1.0, blue: 0.99), Color.white]),
                    startPoint: CGPoint(x: peekRect.midX, y: peekRect.minY),
                    endPoint: CGPoint(x: peekRect.midX, y: peekRect.maxY)
                )
            )
            ctx.stroke(pPath, with: .color(Color(red: 0.24, green: 0.82, blue: 0.72)), lineWidth: 2)
            return
        }

        // Playful wiggle animation for loose retained baby teeth
        var drawRect = rect
        if tooth.isLooseRetained {
            let amp = CGFloat(2.0 + tooth.wiggleProgress * 5.0)
            let dx = sin(CGFloat(now * 9.5 + Double(tooth.slotIndex))) * amp
            drawRect = rect.offsetBy(
                dx: dx,
                dy: tooth.arch == .lower ? -CGFloat(tooth.wiggleProgress * 7) : CGFloat(tooth.wiggleProgress * 7)
            )
        }

        // Permanent tooth crown peeking behind retained baby tooth ("shark tooth")
        if tooth.isLooseRetained && !tooth.isExtracted {
            let tipRect = CGRect(
                x: rect.minX + 3,
                y: tooth.arch == .lower ? rect.minY - 9 : rect.maxY - 5,
                width: rect.width - 6,
                height: 13
            )
            ctx.fill(
                Path(roundedRect: tipRect, cornerRadius: 5),
                with: .linearGradient(
                    Gradient(colors: [Color.white, Color(red: 0.86, green: 0.95, blue: 0.98)]),
                    startPoint: CGPoint(x: tipRect.midX, y: tipRect.minY),
                    endPoint: CGPoint(x: tipRect.midX, y: tipRect.maxY)
                )
            )
        }

        let crownPath = anatomicalCrownPath(in: drawRect, kind: tooth.kind, arch: tooth.arch)

        // Multi-stop pearlescent enamel gradient (cervical warm cream -> luminous ivory -> crisp white tip)
        let plaqueTint = tooth.plaqueDisclosed ? 0.0 : tooth.plaque * 0.14
        let cervicalColor = Color(
            red: 0.96 - plaqueTint * 0.06,
            green: 0.93 - plaqueTint * 0.14,
            blue: 0.86 - plaqueTint * 0.34
        )
        let midEnamel = Color(
            red: 1.0 - plaqueTint * 0.04,
            green: 0.995 - plaqueTint * 0.10,
            blue: 0.975 - plaqueTint * 0.32
        )
        let tipEnamel = Color(
            red: 0.96 - plaqueTint * 0.04,
            green: 0.985 - plaqueTint * 0.08,
            blue: 1.0 - plaqueTint * 0.25
        )

        let startPt = CGPoint(x: drawRect.midX, y: tooth.arch == .upper ? drawRect.minY : drawRect.maxY)
        let endPt = CGPoint(x: drawRect.midX, y: tooth.arch == .upper ? drawRect.maxY : drawRect.minY)

        ctx.drawLayer { layer in
            layer.addFilter(.shadow(color: Color(red: 0.36, green: 0.12, blue: 0.18).opacity(0.22), radius: 2.5, x: 0, y: tooth.arch == .upper ? 2 : -2))
            layer.fill(
                crownPath,
                with: .linearGradient(
                    Gradient(colors: [cervicalColor, midEnamel, tipEnamel]),
                    startPoint: startPt,
                    endPoint: endPt
                )
            )
        }

        // Clipped enamel details: cervical root shadow, occlusal molar groove, vertical gloss highlight
        ctx.drawLayer { layer in
            layer.clip(to: crownPath)

            // Subtle cervical/gumline ambient occlusion shadow
            let neckH = drawRect.height * 0.22
            let neckY = tooth.arch == .upper ? drawRect.minY - 2 : drawRect.maxY - neckH + 2
            let neckRect = CGRect(x: drawRect.minX - 2, y: neckY, width: drawRect.width + 4, height: neckH)
            layer.fill(
                Path(ellipseIn: neckRect),
                with: .color(Color(red: 0.84, green: 0.64, blue: 0.64).opacity(0.22))
            )

            // Occlusal cusp valley shading on molars
            if tooth.kind == .primaryMolar || tooth.kind == .sixYearMolar {
                let grooveY = tooth.arch == .upper ? (drawRect.maxY - drawRect.height * 0.26) : (drawRect.minY + drawRect.height * 0.26)
                var occ = Path()
                occ.move(to: CGPoint(x: drawRect.minX + drawRect.width * 0.22, y: grooveY))
                occ.addQuadCurve(
                    to: CGPoint(x: drawRect.maxX - drawRect.width * 0.22, y: grooveY),
                    control: CGPoint(x: drawRect.midX, y: grooveY + (tooth.arch == .upper ? -4 : 4))
                )
                layer.stroke(occ, with: .color(Color(red: 0.78, green: 0.80, blue: 0.84).opacity(0.55)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }

            // Crisp vertical pearlescent enamel gloss highlight
            let glossRect = CGRect(
                x: drawRect.minX + drawRect.width * 0.17,
                y: drawRect.minY + drawRect.height * 0.15,
                width: drawRect.width * 0.22,
                height: drawRect.height * 0.54
            )
            layer.fill(
                Path(roundedRect: glossRect, cornerRadius: glossRect.width * 0.5),
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0.85), Color.white.opacity(0.18)]),
                    startPoint: CGPoint(x: glossRect.midX, y: glossRect.minY),
                    endPoint: CGPoint(x: glossRect.midX, y: glossRect.maxY)
                )
            )
        }

        // Crisp anatomical outline
        let isHighlighted = engine.highlightToothID == tooth.id
        ctx.stroke(
            crownPath,
            with: .color(isHighlighted ? Color(red: 0.12, green: 0.68, blue: 0.98) : Color(red: 0.74, green: 0.76, blue: 0.82).opacity(0.85)),
            lineWidth: isHighlighted ? 2.4 : 1.15
        )

        // Six-year first permanent molar golden badge indicator
        if tooth.kind == .sixYearMolar {
            let badgeRect = CGRect(
                x: drawRect.midX - 6.5,
                y: tooth.arch == .upper ? drawRect.minY - 12 : drawRect.maxY + 2,
                width: 13,
                height: 10
            )
            ctx.fill(Path(roundedRect: badgeRect, cornerRadius: 4), with: .color(Color(red: 1.0, green: 0.78, blue: 0.18)))
            ctx.stroke(Path(roundedRect: badgeRect, cornerRadius: 4), with: .color(.white.opacity(0.8)), lineWidth: 0.8)
        }

        // 1. Disclosed Plaque: Organic bubbly magenta-violet biofilm cloud with soft glow!
        if tooth.plaque > 0.08 {
            drawPlaqueBiofilm(ctx: &ctx, tooth: tooth, rect: drawRect, crownPath: crownPath)
        }

        // 2. Colorful organic food debris crumbs
        if tooth.foodDebris > 0.08 {
            let alpha = min(1.0, tooth.foodDebris * 1.15)
            let crumb1 = CGRect(x: drawRect.midX - 6.5, y: drawRect.midY - 5.5, width: 5.5, height: 4.5)
            let crumb2 = CGRect(x: drawRect.midX + 1.0, y: drawRect.midY + 2.0, width: 6.0, height: 4.5)
            let crumb3 = CGRect(x: drawRect.midX - 2.0, y: drawRect.midY - 0.5, width: 4.2, height: 3.8)
            ctx.fill(Path(ellipseIn: crumb1), with: .color(Color(red: 0.20, green: 0.70, blue: 0.32).opacity(alpha)))
            ctx.fill(Path(ellipseIn: crumb2), with: .color(Color(red: 0.94, green: 0.52, blue: 0.16).opacity(alpha)))
            ctx.fill(Path(ellipseIn: crumb3), with: .color(Color(red: 0.86, green: 0.24, blue: 0.38).opacity(alpha * 0.9)))
        }

        // 3. Layered crystalline amber-ochre tartar/calculus crust chunks near gumline
        if tooth.tartar > 0.08 {
            drawTartarCrust(ctx: &ctx, tooth: tooth, rect: drawRect)
        }

        // 4. Deep Molar Fissure / Glossy Sealant Layer
        if tooth.needsSealant {
            let midX = drawRect.midX
            let midY = drawRect.midY
            var fissure = Path()
            fissure.move(to: CGPoint(x: midX - drawRect.width * 0.28, y: midY))
            fissure.addLine(to: CGPoint(x: midX + drawRect.width * 0.28, y: midY))
            fissure.move(to: CGPoint(x: midX, y: midY - drawRect.height * 0.20))
            fissure.addLine(to: CGPoint(x: midX, y: midY + drawRect.height * 0.20))

            if tooth.sealantProgress < 0.92 {
                ctx.stroke(fissure, with: .color(Color(red: 0.34, green: 0.28, blue: 0.26).opacity(0.78)), style: StrokeStyle(lineWidth: 2.3, lineCap: .round))
            }
            if tooth.sealantProgress > 0.08 {
                let sColor = tooth.sealantCured
                    ? Color(red: 0.72, green: 0.96, blue: 1.0)
                    : Color(red: 0.44, green: 0.78, blue: 1.0).opacity(0.88)
                ctx.stroke(fissure, with: .color(sColor), style: StrokeStyle(lineWidth: CGFloat(2.2 + tooth.sealantProgress * 3.8), lineCap: .round))
                if !tooth.sealantCured && tooth.sealantProgress >= 0.92 {
                    let pulse = 0.55 + 0.45 * sin(now * 6.0)
                    ctx.stroke(fissure, with: .color(Color(red: 0.20, green: 0.52, blue: 1.0).opacity(pulse)), style: StrokeStyle(lineWidth: 6.5, lineCap: .round))
                }
            }
        }

        // 5. Realistic Multi-Ring Cavity Pit & Glossy Composite Resin Restoration
        if tooth.cavityStage != .none {
            drawCavityAndFilling(ctx: &ctx, tooth: tooth, rect: drawRect, now: now)
        }

        // 6. Strawberry topical numbing gel tint on loose baby teeth
        if tooth.isLooseRetained && tooth.numbingGelApplied && !tooth.isExtracted {
            let gelY = tooth.arch == .lower ? drawRect.maxY - 10 : drawRect.minY
            let gelRect = CGRect(x: drawRect.minX + 1, y: gelY, width: drawRect.width - 2, height: 10)
            ctx.fill(
                Path(roundedRect: gelRect, cornerRadius: 5),
                with: .linearGradient(
                    Gradient(colors: [Color(red: 1.0, green: 0.46, blue: 0.66).opacity(0.75), Color(red: 1.0, green: 0.68, blue: 0.78).opacity(0.45)]),
                    startPoint: CGPoint(x: gelRect.midX, y: gelRect.minY),
                    endPoint: CGPoint(x: gelRect.midX, y: gelRect.maxY)
                )
            )
        }

        // 7. Fluoride varnish minty protective armor glow
        if tooth.fluorideProgress > 0.08 {
            ctx.stroke(
                crownPath,
                with: .color(Color(red: 0.14, green: 0.84, blue: 0.74).opacity(0.80 * tooth.fluorideProgress)),
                lineWidth: 2.5
            )
            if tooth.fluorideProgress >= 0.92 {
                let starPt = CGPoint(x: drawRect.maxX - 5, y: drawRect.minY + 6)
                drawMiniSparkle(ctx: &ctx, center: starPt, radius: 4.8, color: Color(red: 0.16, green: 0.86, blue: 0.78))
            }
        }

        // 8. Lush glossy toothpaste foam bubbles
        if tooth.foamAmount > 0.08 {
            let alpha = min(0.96, tooth.foamAmount)
            drawGlossyBubble(ctx: &ctx, center: CGPoint(x: drawRect.minX + 4, y: drawRect.midY - 4), radius: 6.2, alpha: alpha)
            drawGlossyBubble(ctx: &ctx, center: CGPoint(x: drawRect.midX + 3, y: drawRect.midY + 3), radius: 6.8, alpha: alpha)
            drawGlossyBubble(ctx: &ctx, center: CGPoint(x: drawRect.minX + 8, y: drawRect.midY + 6), radius: 5.0, alpha: alpha * 0.92)
        }

        // 9. Animated enamel sparkle glint on healthy teeth & fresh completion pop
        let recentlySparkled = (now - tooth.sparkleTimestamp) < 1.8
        if recentlySparkled {
            let t = (now - tooth.sparkleTimestamp) / 1.8
            let popRadius = CGFloat(8.5 * sin(t * .pi))
            drawMiniSparkle(ctx: &ctx, center: CGPoint(x: drawRect.midX, y: drawRect.midY), radius: max(3.5, popRadius), color: Color(red: 1.0, green: 0.84, blue: 0.20))
        } else if tooth.isHealthyAndComplete && (engine.progress > 0.20 || engine.isCompleted) {
            let phase = (now * 1.9 + Double(tooth.slotIndex) * 0.75).truncatingRemainder(dividingBy: 3.4)
            if phase < 0.75 {
                let glintScale = CGFloat(sin((phase / 0.75) * .pi))
                let glintPt = CGPoint(x: drawRect.minX + drawRect.width * 0.32, y: drawRect.minY + drawRect.height * 0.30)
                drawMiniSparkle(
                    ctx: &ctx,
                    center: glintPt,
                    radius: 5.2 * glintScale,
                    color: Color(red: 1.0, green: 0.96, blue: 0.74).opacity(Double(glintScale))
                )
            }
        }
    }

    private func drawPlaqueBiofilm(ctx: inout GraphicsContext, tooth: ToothState, rect: CGRect, crownPath: Path) {
        let strength = tooth.plaque
        ctx.drawLayer { layer in
            layer.clip(to: crownPath)

            if tooth.plaqueDisclosed {
                // Organic bubbly magenta-violet biofilm cloud with soft luminous glow
                let baseY = tooth.arch == .upper ? rect.minY + rect.height * 0.36 : rect.maxY - rect.height * 0.36
                let cloudW = rect.width * CGFloat(0.55 + 0.42 * strength)
                let cloudH = rect.height * CGFloat(0.45 + 0.38 * strength)

                let glowRect = CGRect(x: rect.midX - cloudW * 0.62, y: baseY - cloudH * 0.60, width: cloudW * 1.24, height: cloudH * 1.20)
                layer.fill(
                    Path(ellipseIn: glowRect),
                    with: .radialGradient(
                        Gradient(colors: [
                            Color(red: 0.86, green: 0.14, blue: 0.62).opacity(0.62 * strength),
                            Color(red: 0.64, green: 0.16, blue: 0.78).opacity(0.0)
                        ]),
                        center: CGPoint(x: rect.midX, y: baseY),
                        startRadius: 2,
                        endRadius: max(cloudW, cloudH) * 0.65
                    )
                )

                // Organic clustered biofilm lobes
                let offsets: [(CGFloat, CGFloat, CGFloat)] = [
                    (-0.22, -0.06, 0.32),
                    (0.18, -0.08, 0.30),
                    (0.0, 0.08, 0.34),
                    (-0.14, 0.16, 0.24),
                    (0.16, 0.14, 0.22)
                ]
                for (ox, oy, radFactor) in offsets {
                    let r = rect.width * radFactor * CGFloat(0.55 + 0.45 * strength)
                    let cx = rect.midX + rect.width * ox
                    let cy = baseY + rect.height * oy
                    let bRect = CGRect(x: cx - r, y: cy - r * 0.85, width: r * 2, height: r * 1.7)
                    layer.fill(
                        Path(ellipseIn: bRect),
                        with: .radialGradient(
                            Gradient(colors: [
                                Color(red: 0.98, green: 0.34, blue: 0.74).opacity(0.76 * strength),
                                Color(red: 0.74, green: 0.12, blue: 0.56).opacity(0.68 * strength)
                            ]),
                            center: CGPoint(x: cx - r * 0.25, y: cy - r * 0.25),
                            startRadius: 1,
                            endRadius: r
                        )
                    )
                }
            } else {
                // Subtle natural yellowish-cream plaque biofilm near cervical margin
                let filmRect = rect.insetBy(dx: 2.0, dy: 4.0)
                layer.fill(
                    Path(ellipseIn: filmRect),
                    with: .color(Color(red: 0.94, green: 0.86, blue: 0.42).opacity(0.40 * strength))
                )
            }
        }
    }

    private func drawTartarCrust(ctx: inout GraphicsContext, tooth: ToothState, rect: CGRect) {
        let strength = CGFloat(max(0.28, tooth.tartar))
        let crustH = rect.height * 0.36 * strength
        let baseY = tooth.arch == .upper ? rect.minY + 0.5 : rect.maxY - 0.5
        let dir: CGFloat = tooth.arch == .upper ? 1.0 : -1.0

        // Jagged crystalline multi-facet tartar crust polygon hugging cervical gumline
        var crust = Path()
        crust.move(to: CGPoint(x: rect.minX + 1.5, y: baseY))
        crust.addLine(to: CGPoint(x: rect.maxX - 1.5, y: baseY))
        crust.addLine(to: CGPoint(x: rect.maxX - 2.0, y: baseY + dir * crustH * 0.72))
        crust.addLine(to: CGPoint(x: rect.minX + rect.width * 0.72, y: baseY + dir * crustH * 1.05))
        crust.addLine(to: CGPoint(x: rect.midX, y: baseY + dir * crustH * 0.80))
        crust.addLine(to: CGPoint(x: rect.minX + rect.width * 0.28, y: baseY + dir * crustH * 1.08))
        crust.addLine(to: CGPoint(x: rect.minX + 2.0, y: baseY + dir * crustH * 0.68))
        crust.closeSubpath()

        ctx.fill(
            crust,
            with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.64, green: 0.44, blue: 0.14),
                    Color(red: 0.84, green: 0.66, blue: 0.26),
                    Color(red: 0.92, green: 0.78, blue: 0.40)
                ]),
                startPoint: CGPoint(x: rect.midX, y: baseY),
                endPoint: CGPoint(x: rect.midX, y: baseY + dir * crustH)
            )
        )
        ctx.stroke(crust, with: .color(Color(red: 0.48, green: 0.32, blue: 0.10).opacity(0.75)), lineWidth: 1.0)

        // Crystalline mineral facet specks on crust
        let facet1 = CGRect(x: rect.minX + rect.width * 0.22, y: baseY + dir * crustH * 0.35 - 1.5, width: 4.0, height: 2.5)
        let facet2 = CGRect(x: rect.minX + rect.width * 0.56, y: baseY + dir * crustH * 0.45 - 1.5, width: 4.5, height: 2.5)
        ctx.fill(Path(roundedRect: facet1, cornerRadius: 1), with: .color(Color(red: 1.0, green: 0.92, blue: 0.66).opacity(0.70)))
        ctx.fill(Path(roundedRect: facet2, cornerRadius: 1), with: .color(Color(red: 1.0, green: 0.92, blue: 0.66).opacity(0.58)))
    }

    private func drawCavityAndFilling(ctx: inout GraphicsContext, tooth: ToothState, rect: CGRect, now: TimeInterval) {
        let isInterproximal = tooth.cavityStage == .hiddenInterproximal
        let holeW = rect.width * (tooth.cavityStage == .moderateDentin ? 0.54 : 0.44)
        let holeH = rect.height * (tooth.cavityStage == .moderateDentin ? 0.42 : 0.34)
        let holeX = isInterproximal ? (rect.maxX - holeW * 0.88) : (rect.midX - holeW * 0.5)
        let holeY = rect.midY - holeH * 0.5
        let holeRect = CGRect(x: holeX, y: holeY, width: holeW, height: holeH)

        if !tooth.xrayRevealed {
            // Subtle interproximal shadow hint before X-ray
            ctx.fill(Path(ellipseIn: holeRect.insetBy(dx: 3, dy: 3)), with: .color(Color.gray.opacity(0.16)))
        } else if tooth.decayRemaining > 0.08 {
            // Realistic dark multi-ring cavity pit (outer demineralized halo -> espresso dentin -> deep core)
            let decayScale = CGFloat(0.45 + 0.55 * tooth.decayRemaining)
            let dW = holeW * decayScale
            let dH = holeH * decayScale
            let dRect = CGRect(x: holeRect.midX - dW * 0.5, y: holeRect.midY - dH * 0.5, width: dW, height: dH)

            // Outer amber-brown demineralization ring
            ctx.fill(
                Path(ellipseIn: dRect.insetBy(dx: -1.8, dy: -1.8)),
                with: .color(Color(red: 0.62, green: 0.40, blue: 0.20).opacity(0.55))
            )
            // Mid dark espresso ring
            ctx.fill(
                Path(ellipseIn: dRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.10, green: 0.06, blue: 0.05),
                        Color(red: 0.26, green: 0.16, blue: 0.11),
                        Color(red: 0.46, green: 0.28, blue: 0.16)
                    ]),
                    center: CGPoint(x: dRect.midX, y: dRect.midY),
                    startRadius: 1,
                    endRadius: max(dW, dH) * 0.55
                )
            )
        } else if tooth.needsFilling {
            // Clean cavity preparation recess
            ctx.fill(
                Path(ellipseIn: holeRect),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.76, green: 0.80, blue: 0.86), Color(red: 0.88, green: 0.90, blue: 0.94)]),
                    center: CGPoint(x: holeRect.midX, y: holeRect.midY),
                    startRadius: 1,
                    endRadius: max(holeW, holeH) * 0.55
                )
            )

            // Smooth glossy composite resin filling
            if tooth.fillingProgress > 0.05 {
                let inset = CGFloat(1.0 - tooth.fillingProgress) * 3.2
                let fRect = holeRect.insetBy(dx: inset, dy: inset)
                let topCol = tooth.fillingCured ? Color.white : Color(red: 0.86, green: 0.95, blue: 1.0)
                let botCol = tooth.fillingCured ? Color(red: 0.94, green: 0.97, blue: 0.99) : Color(red: 0.68, green: 0.86, blue: 1.0)
                ctx.fill(
                    Path(ellipseIn: fRect),
                    with: .linearGradient(
                        Gradient(colors: [topCol, botCol]),
                        startPoint: CGPoint(x: fRect.minX, y: fRect.minY),
                        endPoint: CGPoint(x: fRect.maxX, y: fRect.maxY)
                    )
                )
                // Glossy resin specular glint
                let dotR = max(1.8, fRect.width * 0.18)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: fRect.minX + fRect.width * 0.24, y: fRect.minY + fRect.height * 0.22, width: dotR, height: dotR)),
                    with: .color(.white.opacity(0.9))
                )

                if !tooth.fillingCured && tooth.fillingProgress >= 0.92 {
                    let pulse = 0.55 + 0.45 * sin(now * 6.5)
                    ctx.stroke(
                        Path(ellipseIn: fRect.insetBy(dx: -1, dy: -1)),
                        with: .color(Color(red: 0.16, green: 0.48, blue: 1.0).opacity(pulse)),
                        lineWidth: 2.2
                    )
                }
            }
        }
    }

    // MARK: - Glossy Particles & Dramatic Active Tool FX

    private func drawParticles(ctx: inout GraphicsContext) {
        for p in engine.particles {
            let alpha = max(0, min(1, p.life / p.maxLife))
            let center = CGPoint(x: p.x, y: p.y)
            switch p.kind {
            case .sparkle:
                drawMiniSparkle(ctx: &ctx, center: center, radius: p.size * 0.72, color: p.color.opacity(alpha))
            case .foam:
                drawGlossyBubble(ctx: &ctx, center: center, radius: p.size * 0.52, alpha: alpha)
            case .waterMist:
                let r = p.size * 0.48
                let dropRect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                ctx.fill(
                    Path(ellipseIn: dropRect),
                    with: .radialGradient(
                        Gradient(colors: [Color.white.opacity(alpha * 0.9), p.color.opacity(alpha)]),
                        center: CGPoint(x: p.x - r * 0.25, y: p.y - r * 0.25),
                        startRadius: 0.5,
                        endRadius: r
                    )
                )
            case .tartarChip:
                let chip = CGRect(x: p.x - p.size * 0.45, y: p.y - p.size * 0.35, width: p.size * 0.9, height: p.size * 0.7)
                ctx.fill(Path(roundedRect: chip, cornerRadius: 1.5), with: .color(p.color.opacity(alpha)))
            case .blueGlow, .pinkDye:
                let r = p.size * 0.65
                let gRect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                ctx.fill(
                    Path(ellipseIn: gRect),
                    with: .radialGradient(
                        Gradient(colors: [Color.white.opacity(alpha * 0.85), p.color.opacity(alpha * 0.75), p.color.opacity(0.0)]),
                        center: center,
                        startRadius: 0.5,
                        endRadius: r
                    )
                )
            }
        }
    }

    private func drawGlossyBubble(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, alpha: Double) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        ctx.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(
                Gradient(colors: [
                    Color.white.opacity(alpha),
                    Color(red: 0.88, green: 0.97, blue: 1.0).opacity(alpha * 0.92),
                    Color(red: 0.72, green: 0.90, blue: 1.0).opacity(alpha * 0.55)
                ]),
                center: CGPoint(x: center.x - radius * 0.25, y: center.y - radius * 0.25),
                startRadius: 0.5,
                endRadius: radius
            )
        )
        ctx.stroke(Path(ellipseIn: rect), with: .color(Color.white.opacity(alpha * 0.75)), lineWidth: 0.8)
        let hiR = max(1.2, radius * 0.28)
        ctx.fill(
            Path(ellipseIn: CGRect(x: center.x - radius * 0.45, y: center.y - radius * 0.45, width: hiR, height: hiR)),
            with: .color(Color.white.opacity(alpha))
        )
    }

    private func drawActiveToolFX(ctx: inout GraphicsContext, pointer: CGPoint, rects: [CGRect], now: TimeInterval) {
        switch engine.selectedTool {
        case .curingLight:
            // Volumetric blue LED cone beam projecting downward from floating tool tip onto tooth
            let tipOrigin = CGPoint(x: pointer.x, y: pointer.y - 44)
            var beam = Path()
            beam.move(to: CGPoint(x: tipOrigin.x - 8, y: tipOrigin.y + 8))
            beam.addLine(to: CGPoint(x: tipOrigin.x + 8, y: tipOrigin.y + 8))
            beam.addLine(to: CGPoint(x: pointer.x + 36, y: pointer.y + 12))
            beam.addLine(to: CGPoint(x: pointer.x - 36, y: pointer.y + 12))
            beam.closeSubpath()

            ctx.fill(
                beam,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.65, green: 0.92, blue: 1.0).opacity(0.82),
                        Color(red: 0.16, green: 0.52, blue: 1.0).opacity(0.55),
                        Color(red: 0.16, green: 0.44, blue: 1.0).opacity(0.08)
                    ]),
                    startPoint: tipOrigin,
                    endPoint: CGPoint(x: pointer.x, y: pointer.y + 14)
                )
            )

            // Intense blue-cyan contact halo + lens flare cross
            let glowR: CGFloat = 46
            let glowRect = CGRect(x: pointer.x - glowR, y: pointer.y - glowR, width: glowR * 2, height: glowR * 2)
            ctx.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color.white.opacity(0.88),
                        Color(red: 0.30, green: 0.72, blue: 1.0).opacity(0.72),
                        Color(red: 0.16, green: 0.42, blue: 1.0).opacity(0.0)
                    ]),
                    center: pointer,
                    startRadius: 2,
                    endRadius: glowR
                )
            )

            // Lens flare horizontal & vertical shimmer rays
            let flarePulse = CGFloat(0.85 + 0.25 * sin(now * 14.0))
            var flare = Path()
            flare.move(to: CGPoint(x: pointer.x - 26 * flarePulse, y: pointer.y))
            flare.addLine(to: CGPoint(x: pointer.x + 26 * flarePulse, y: pointer.y))
            flare.move(to: CGPoint(x: pointer.x, y: pointer.y - 18 * flarePulse))
            flare.addLine(to: CGPoint(x: pointer.x, y: pointer.y + 18 * flarePulse))
            ctx.stroke(flare, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))

            // Radial charge progress ring
            let ringR: CGFloat = 29
            ctx.stroke(
                Path(ellipseIn: CGRect(x: pointer.x - ringR, y: pointer.y - ringR, width: ringR * 2, height: ringR * 2)),
                with: .color(Color.white.opacity(0.28)),
                lineWidth: 4.5
            )
            if engine.curingCharge > 0.02 {
                var ring = Path()
                ring.addArc(
                    center: pointer,
                    radius: ringR,
                    startAngle: .degrees(-90),
                    endAngle: .degrees(-90 + 360 * engine.curingCharge),
                    clockwise: false
                )
                ctx.stroke(
                    ring,
                    with: .linearGradient(
                        Gradient(colors: [Color.white, Color(red: 0.44, green: 0.94, blue: 1.0)]),
                        startPoint: CGPoint(x: pointer.x, y: pointer.y - ringR),
                        endPoint: CGPoint(x: pointer.x, y: pointer.y + ringR)
                    ),
                    style: StrokeStyle(lineWidth: 4.8, lineCap: .round)
                )
            }

        case .ultrasonicScaler:
            // Expanding ultrasonic cyan shockwave rings!
            for waveIdx in 0..<3 {
                let phase = (now * 3.4 + Double(waveIdx) * 0.33).truncatingRemainder(dividingBy: 1.0)
                let waveR = CGFloat(8 + phase * 32)
                let waveAlpha = (1.0 - phase) * 0.85
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: pointer.x - waveR, y: pointer.y - waveR, width: waveR * 2, height: waveR * 2)),
                    with: .color(Color(red: 0.24, green: 0.86, blue: 1.0).opacity(waveAlpha)),
                    lineWidth: CGFloat(2.8 - phase * 1.8)
                )
            }

        case .electricBrush:
            // Soft vibrating orbital bristle ring
            let jitterX = CGFloat(sin(now * 42.0)) * 2.2
            let jitterY = CGFloat(cos(now * 38.0)) * 2.2
            let r: CGFloat = 22
            ctx.stroke(
                Path(ellipseIn: CGRect(x: pointer.x + jitterX - r, y: pointer.y + jitterY - r, width: r * 2, height: r * 2)),
                with: .color(Color(red: 0.20, green: 0.82, blue: 0.88).opacity(0.45)),
                style: StrokeStyle(lineWidth: 2.5, dash: [5, 4])
            )

        case .suctionTube:
            // Inward-pulling suction vortex arcs
            for ringIdx in 0..<2 {
                let phase = 1.0 - (now * 2.8 + Double(ringIdx) * 0.5).truncatingRemainder(dividingBy: 1.0)
                let r = CGFloat(6 + phase * 26)
                var arc = Path()
                let startDeg = now * 220 + Double(ringIdx) * 180
                arc.addArc(center: pointer, radius: r, startAngle: .degrees(startDeg), endAngle: .degrees(startDeg + 150), clockwise: false)
                ctx.stroke(arc, with: .color(Color(red: 0.40, green: 0.78, blue: 1.0).opacity(phase * 0.75)), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }

        case .soothingRinse, .gentleDrill:
            // Sparkling aqua mist spray halo
            let r: CGFloat = 24
            ctx.fill(
                Path(ellipseIn: CGRect(x: pointer.x - r, y: pointer.y - r, width: r * 2, height: r * 2)),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.42, green: 0.90, blue: 1.0).opacity(0.42), Color.clear]),
                    center: pointer,
                    startRadius: 2,
                    endRadius: r
                )
            )

        case .fluorideBrush:
            let r: CGFloat = 24
            ctx.fill(
                Path(ellipseIn: CGRect(x: pointer.x - r, y: pointer.y - r, width: r * 2, height: r * 2)),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.16, green: 0.88, blue: 0.74).opacity(0.42), Color.clear]),
                    center: pointer,
                    startRadius: 2,
                    endRadius: r
                )
            )

        case .xrayScanner:
            // Interactive pediatric mini X-ray lens showing roots, hidden cavities, and permanent tooth buds
            let lensR: CGFloat = 56
            let lensRect = CGRect(x: pointer.x - lensR, y: pointer.y - lensR, width: lensR * 2, height: lensR * 2)
            ctx.fill(Path(ellipseIn: lensRect), with: .color(Color(red: 0.04, green: 0.13, blue: 0.28).opacity(0.86)))

            ctx.drawLayer { layer in
                layer.clip(to: Path(ellipseIn: lensRect))
                for (idx, tooth) in engine.teeth.enumerated() where idx < rects.count {
                    let r = rects[idx]
                    guard r.insetBy(dx: -24, dy: -24).intersects(lensRect) else { continue }
                    let xCrown = anatomicalCrownPath(in: r, kind: tooth.kind, arch: tooth.arch)
                    layer.fill(xCrown, with: .color(Color(red: 0.72, green: 0.92, blue: 1.0).opacity(0.75)))

                    // Root outline
                    let rootY = tooth.arch == .upper ? r.minY - 16 : r.maxY
                    let rootRect = CGRect(x: r.midX - r.width * 0.24, y: rootY, width: r.width * 0.48, height: tooth.isLooseRetained ? 8 : 16)
                    layer.fill(Path(roundedRect: rootRect, cornerRadius: 4), with: .color(Color(red: 0.56, green: 0.82, blue: 0.98).opacity(0.55)))

                    if tooth.cavityStage == .hiddenInterproximal || tooth.decayRemaining > 0.08 {
                        let spot = CGRect(x: r.maxX - 11, y: r.midY - 6, width: 10, height: 12)
                        layer.fill(Path(ellipseIn: spot), with: .color(Color(red: 1.0, green: 0.34, blue: 0.38)))
                    }
                    if tooth.isLooseRetained && !tooth.isExtracted {
                        let budY = tooth.arch == .lower ? r.maxY + 6 : r.minY - 24
                        let budRect = CGRect(x: r.minX + 2, y: budY, width: r.width - 4, height: 18)
                        layer.fill(Path(roundedRect: budRect, cornerRadius: 6), with: .color(Color(red: 0.42, green: 1.0, blue: 0.78)))
                    }
                }

                // Subtle animated radiograph scanline
                let scanOffset = CGFloat((now * 58).truncatingRemainder(dividingBy: Double(lensR * 2))) - lensR
                var scanLine = Path()
                scanLine.move(to: CGPoint(x: pointer.x - lensR, y: pointer.y + scanOffset))
                scanLine.addLine(to: CGPoint(x: pointer.x + lensR, y: pointer.y + scanOffset))
                layer.stroke(scanLine, with: .color(Color(red: 0.46, green: 0.92, blue: 1.0).opacity(0.45)), lineWidth: 2)
            }

            ctx.stroke(Path(ellipseIn: lensRect), with: .color(Color(red: 0.38, green: 0.84, blue: 1.0)), lineWidth: 3.2)

        default:
            break
        }
    }

    private func drawCureFlashBurst(ctx: inout GraphicsContext, at pt: CGPoint, progress: Double) {
        let alpha = max(0, 1.0 - progress)
        let r = CGFloat(14 + progress * 48)
        let rect = CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)
        ctx.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(
                Gradient(colors: [
                    Color.white.opacity(alpha),
                    Color(red: 0.56, green: 0.92, blue: 1.0).opacity(alpha * 0.72),
                    Color.clear
                ]),
                center: pt,
                startRadius: 2,
                endRadius: r
            )
        )
        drawMiniSparkle(ctx: &ctx, center: pt, radius: CGFloat(16 * (1.0 - progress * 0.35)), color: Color.white.opacity(alpha))
    }

    private func toolCursorOverlay(at pointer: CGPoint, in size: CGSize) -> some View {
        let clampedX = min(max(30, pointer.x), size.width - 30)
        let clampedY = max(24, pointer.y - 46)
        return ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [engine.selectedTool.tintColor.opacity(0.92), engine.selectedTool.tintColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 42, height: 42)
                .overlay(Circle().strokeBorder(.white.opacity(0.75), lineWidth: 2))
                .shadow(color: engine.selectedTool.tintColor.opacity(0.45), radius: 7, y: 3)
            Image(systemName: engine.selectedTool.symbolName)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
        }
        .position(x: clampedX, y: clampedY)
        .allowsHitTesting(false)
    }

    private func drawMiniSparkle(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        var path = Path()
        for i in 0..<8 {
            let angle = CGFloat(i) * .pi / 4.0
            let rad = (i % 2 == 0) ? radius : radius * 0.32
            let pt = CGPoint(x: center.x + cos(angle) * rad, y: center.y + sin(angle) * rad)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        ctx.fill(path, with: .color(color))
    }
}
