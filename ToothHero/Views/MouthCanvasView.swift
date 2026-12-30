import SwiftUI

/// Interactive 2D vector pediatric mouth canvas.
/// Renders standard 20 primary teeth (+ optional 4 six-year first permanent molars),
/// live pathology layers, X-ray lens overlay, curing light beam, and particle FX.
struct MouthCanvasView: View {
    @ObservedObject var engine: ClinicSessionEngine
    @State private var lastTick: Date = Date()

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let rects = computeToothRects(in: size)

            TimelineView(.animation) { timeline in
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
                                now: timeline.date.timeIntervalSinceReferenceDate
                            )
                        }

                        drawParticles(ctx: &ctx)

                        if let pointer = engine.activePointer, engine.isPointerDown {
                            drawActiveToolFX(ctx: &ctx, pointer: pointer, rects: rects)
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

        let horizontalPad = max(14, size.width * 0.055)
        let usableWidth = max(120, size.width - horizontalPad * 2)

        func archRects(for list: [ToothState], isUpper: Bool) -> [String: CGRect] {
            let totalWeight = list.reduce(CGFloat(0)) { $0 + $1.kind.widthFactor }
            let spacing: CGFloat = 2.6
            let netWidth = max(60, usableWidth - spacing * CGFloat(max(0, list.count - 1)))
            let unitW = netWidth / max(1, totalWeight)
            let baseH = min(size.height * 0.23, max(34, unitW * 1.48))

            var cursorX = horizontalPad
            var map: [String: CGRect] = [:]
            let midIndex = Double(max(1, list.count - 1)) / 2.0

            for (i, tooth) in list.enumerated() {
                let tw = unitW * tooth.kind.widthFactor
                let th = baseH * tooth.kind.heightFactor
                // Subtle natural dental arch curve
                let norm = (Double(i) - midIndex) / max(1.0, midIndex) // -1...1
                let archCurve = CGFloat(norm * norm) * min(22, size.height * 0.072)
                let y: CGFloat
                if isUpper {
                    y = size.height * 0.21 + archCurve
                } else {
                    y = size.height * 0.79 - th - archCurve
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

    // MARK: - Mouth & Gingiva Rendering

    private func drawMouthBackdrop(ctx: inout GraphicsContext, size: CGSize) {
        // Outer friendly pink lip border
        let outerRect = CGRect(x: 6, y: 8, width: size.width - 12, height: size.height - 16)
        let outerPath = Path(roundedRect: outerRect, cornerRadius: min(size.width, size.height) * 0.28)
        ctx.fill(outerPath, with: .color(Color(red: 0.96, green: 0.52, blue: 0.60)))

        // Inner warm mouth cavity
        let innerRect = outerRect.insetBy(dx: 10, dy: 10)
        let innerPath = Path(roundedRect: innerRect, cornerRadius: min(size.width, size.height) * 0.24)
        ctx.fill(
            innerPath,
            with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.46, green: 0.14, blue: 0.22),
                    Color(red: 0.62, green: 0.20, blue: 0.30),
                    Color(red: 0.48, green: 0.15, blue: 0.23)
                ]),
                startPoint: CGPoint(x: size.width * 0.5, y: 0),
                endPoint: CGPoint(x: size.width * 0.5, y: size.height)
            )
        )

        // Friendly soft cartoon tongue in center
        let tongueW = size.width * 0.46
        let tongueH = size.height * 0.26
        let tongueRect = CGRect(
            x: (size.width - tongueW) * 0.5,
            y: size.height * 0.48 - tongueH * 0.28,
            width: tongueW,
            height: tongueH
        )
        ctx.fill(Path(ellipseIn: tongueRect), with: .color(Color(red: 0.92, green: 0.44, blue: 0.53).opacity(0.85)))
        var groove = Path()
        groove.move(to: CGPoint(x: size.width * 0.5, y: tongueRect.minY + 8))
        groove.addLine(to: CGPoint(x: size.width * 0.5, y: tongueRect.maxY - 12))
        ctx.stroke(groove, with: .color(Color(red: 0.78, green: 0.30, blue: 0.40).opacity(0.45)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
    }

    private func drawGingiva(ctx: inout GraphicsContext, size: CGSize, rects: [CGRect]) {
        // Upper gum band
        let upperGum = CGRect(x: 16, y: 18, width: size.width - 32, height: size.height * 0.25)
        ctx.fill(
            Path(roundedRect: upperGum, cornerRadius: 34),
            with: .color(Color(red: 0.98, green: 0.64, blue: 0.71))
        )

        // Lower gum band
        let lowerGum = CGRect(x: 16, y: size.height * 0.75 - 18, width: size.width - 32, height: size.height * 0.25)
        ctx.fill(
            Path(roundedRect: lowerGum, cornerRadius: 34),
            with: .color(Color(red: 0.98, green: 0.64, blue: 0.71))
        )

        // Draw gingivitis redness halos around inflamed teeth
        for (idx, tooth) in engine.teeth.enumerated() where tooth.gingivitis > 0.05 && idx < rects.count {
            let r = rects[idx]
            let gumY = tooth.arch == .upper ? r.minY - 8 : r.maxY - 4
            let inflRect = CGRect(x: r.minX - 3, y: gumY, width: r.width + 6, height: 14)
            ctx.fill(
                Path(ellipseIn: inflRect),
                with: .color(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.68 * tooth.gingivitis))
            )
        }
    }

    // MARK: - Individual Tooth Rendering

    private func drawTooth(ctx: inout GraphicsContext, tooth: ToothState, rect: CGRect, now: TimeInterval) {
        // If retained loose baby tooth was extracted, draw the cute new permanent tooth peeking out!
        if tooth.isLooseRetained && tooth.isExtracted {
            let peekH = rect.height * 0.48
            let peekY = tooth.arch == .upper ? rect.minY : rect.maxY - peekH
            let peekRect = CGRect(x: rect.minX + 2, y: peekY, width: rect.width - 4, height: peekH)
            let pPath = Path(roundedRect: peekRect, cornerRadius: min(10, peekRect.width * 0.32))
            ctx.fill(pPath, with: .color(.white))
            ctx.stroke(pPath, with: .color(Color(red: 0.45, green: 0.85, blue: 0.78)), lineWidth: 2)
            return
        }

        // Slight wiggle offset for loose baby teeth
        var drawRect = rect
        if tooth.isLooseRetained {
            let amp = CGFloat(2.0 + tooth.wiggleProgress * 4.5)
            let dx = sin(CGFloat(now * 9.0 + Double(tooth.slotIndex))) * amp
            drawRect = rect.offsetBy(dx: dx, dy: tooth.arch == .lower ? -CGFloat(tooth.wiggleProgress * 6) : CGFloat(tooth.wiggleProgress * 6))
        }

        // Permanent tooth crown peeking behind retained baby tooth ("shark tooth")
        if tooth.isLooseRetained && !tooth.isExtracted {
            let tipRect = CGRect(
                x: rect.minX + 3,
                y: tooth.arch == .lower ? rect.minY - 8 : rect.maxY - 6,
                width: rect.width - 6,
                height: 12
            )
            ctx.fill(Path(roundedRect: tipRect, cornerRadius: 5), with: .color(Color(red: 0.94, green: 0.98, blue: 1.0)))
        }

        // Base crown shape (rounded pediatric enamel)
        let cornerR = min(drawRect.width * 0.36, 11)
        let crownPath = Path(roundedRect: drawRect, cornerRadius: cornerR)

        // Enamel color slightly tinted if heavy plaque/tartar
        let plaqueTint = tooth.plaqueDisclosed ? 0.0 : tooth.plaque * 0.14
        let baseColor = Color(
            red: 1.0 - plaqueTint * 0.05,
            green: 0.995 - plaqueTint * 0.12,
            blue: 0.98 - plaqueTint * 0.38
        )
        ctx.fill(crownPath, with: .color(baseColor))

        // Highlight glossy sheen on enamel
        let sheenRect = CGRect(
            x: drawRect.minX + drawRect.width * 0.18,
            y: drawRect.minY + drawRect.height * 0.14,
            width: drawRect.width * 0.22,
            height: drawRect.height * 0.45
        )
        ctx.fill(Path(roundedRect: sheenRect, cornerRadius: 4), with: .color(.white.opacity(0.65)))

        // Outline
        let isHighlighted = engine.highlightToothID == tooth.id
        ctx.stroke(
            crownPath,
            with: .color(isHighlighted ? Color(red: 0.18, green: 0.65, blue: 0.96) : Color(red: 0.80, green: 0.83, blue: 0.88)),
            lineWidth: isHighlighted ? 2.4 : 1.2
        )

        // Six-year first permanent molar badge ("6")
        if tooth.kind == .sixYearMolar {
            let badgeRect = CGRect(x: drawRect.midX - 7, y: tooth.arch == .upper ? drawRect.minY - 12 : drawRect.maxY + 2, width: 14, height: 11)
            ctx.fill(Path(roundedRect: badgeRect, cornerRadius: 4), with: .color(Color(red: 1.0, green: 0.80, blue: 0.22)))
        }

        // 1. Disclosed pink plaque OR subtle natural plaque film
        if tooth.plaque > 0.08 {
            let plaqueRect = drawRect.insetBy(dx: 2.5, dy: 3.5)
            let pColor: Color = tooth.plaqueDisclosed
                ? Color(red: 0.92, green: 0.20, blue: 0.56).opacity(0.68 * tooth.plaque)
                : Color(red: 0.95, green: 0.86, blue: 0.42).opacity(0.42 * tooth.plaque)
            ctx.fill(Path(roundedRect: plaqueRect, cornerRadius: cornerR * 0.7), with: .color(pColor))
        }

        // 2. Food debris colorful crumbs
        if tooth.foodDebris > 0.08 {
            let alpha = min(1.0, tooth.foodDebris * 1.1)
            let crumb1 = CGRect(x: drawRect.midX - 6, y: drawRect.midY - 5, width: 5, height: 4)
            let crumb2 = CGRect(x: drawRect.midX + 1, y: drawRect.midY + 2, width: 6, height: 4)
            ctx.fill(Path(ellipseIn: crumb1), with: .color(Color(red: 0.24, green: 0.70, blue: 0.34).opacity(alpha)))
            ctx.fill(Path(ellipseIn: crumb2), with: .color(Color(red: 0.92, green: 0.54, blue: 0.20).opacity(alpha)))
        }

        // 3. Hard calcified tartar band along gumline
        if tooth.tartar > 0.08 {
            let tH = drawRect.height * 0.34 * CGFloat(max(0.35, tooth.tartar))
            let tY = tooth.arch == .upper ? drawRect.minY + 1 : drawRect.maxY - tH - 1
            let tRect = CGRect(x: drawRect.minX + 2, y: tY, width: drawRect.width - 4, height: tH)
            ctx.fill(
                Path(roundedRect: tRect, cornerRadius: 4),
                with: .color(Color(red: 0.78, green: 0.62, blue: 0.28).opacity(0.92))
            )
            ctx.stroke(
                Path(roundedRect: tRect, cornerRadius: 4),
                with: .color(Color(red: 0.56, green: 0.42, blue: 0.16).opacity(0.65)),
                lineWidth: 1
            )
        }

        // 4. Deep Molar Fissure / Sealant Layer
        if tooth.needsSealant {
            let midX = drawRect.midX
            let midY = drawRect.midY
            var fissure = Path()
            fissure.move(to: CGPoint(x: midX - drawRect.width * 0.28, y: midY))
            fissure.addLine(to: CGPoint(x: midX + drawRect.width * 0.28, y: midY))
            fissure.move(to: CGPoint(x: midX, y: midY - drawRect.height * 0.22))
            fissure.addLine(to: CGPoint(x: midX, y: midY + drawRect.height * 0.22))

            if tooth.sealantProgress < 0.92 {
                ctx.stroke(fissure, with: .color(Color(red: 0.36, green: 0.32, blue: 0.30).opacity(0.75)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
            if tooth.sealantProgress > 0.08 {
                let sColor = tooth.sealantCured
                    ? Color(red: 0.74, green: 0.95, blue: 0.98)
                    : Color(red: 0.52, green: 0.80, blue: 0.98).opacity(0.85)
                ctx.stroke(fissure, with: .color(sColor), style: StrokeStyle(lineWidth: CGFloat(2.0 + tooth.sealantProgress * 3.5), lineCap: .round))
            }
        }

        // 5. Caries / Cavity Preparation / Composite Resin / Cured State
        if tooth.cavityStage != .none {
            let isInterproximal = tooth.cavityStage == .hiddenInterproximal
            let holeW = drawRect.width * (tooth.cavityStage == .moderateDentin ? 0.54 : 0.44)
            let holeH = drawRect.height * (tooth.cavityStage == .moderateDentin ? 0.42 : 0.34)
            let holeX = isInterproximal ? (drawRect.maxX - holeW * 0.88) : (drawRect.midX - holeW * 0.5)
            let holeY = drawRect.midY - holeH * 0.5
            let holeRect = CGRect(x: holeX, y: holeY, width: holeW, height: holeH)

            if !tooth.xrayRevealed {
                // Hidden interproximal caries only shows a tiny subtle shadow before X-ray
                ctx.fill(Path(ellipseIn: holeRect.insetBy(dx: 3, dy: 3)), with: .color(Color.gray.opacity(0.16)))
            } else if tooth.decayRemaining > 0.08 {
                let decayScale = CGFloat(0.45 + 0.55 * tooth.decayRemaining)
                let dW = holeW * decayScale
                let dH = holeH * decayScale
                let dRect = CGRect(x: holeRect.midX - dW * 0.5, y: holeRect.midY - dH * 0.5, width: dW, height: dH)
                ctx.fill(Path(ellipseIn: dRect), with: .color(Color(red: 0.24, green: 0.16, blue: 0.12)))
                ctx.stroke(Path(ellipseIn: dRect), with: .color(Color(red: 0.56, green: 0.36, blue: 0.18)), lineWidth: 1.4)
            } else if tooth.needsFilling {
                // Cleaned cavity preparation
                ctx.fill(Path(ellipseIn: holeRect), with: .color(Color(red: 0.84, green: 0.87, blue: 0.91)))
                if tooth.fillingProgress > 0.05 {
                    let fRect = holeRect.insetBy(dx: CGFloat(1.0 - tooth.fillingProgress) * 3.0, dy: CGFloat(1.0 - tooth.fillingProgress) * 3.0)
                    let fColor: Color = tooth.fillingCured
                        ? Color(red: 0.98, green: 0.99, blue: 1.0)
                        : Color(red: 0.82, green: 0.93, blue: 1.0)
                    ctx.fill(Path(ellipseIn: fRect), with: .color(fColor))
                    if !tooth.fillingCured && tooth.fillingProgress >= 0.92 {
                        // Gentle pulsing blue border showing it's ready for blue curing light
                        ctx.stroke(Path(ellipseIn: fRect), with: .color(Color(red: 0.20, green: 0.50, blue: 1.0)), lineWidth: 1.8)
                    }
                }
            }
        }

        // 6. Strawberry topical numbing gel tint on loose baby teeth
        if tooth.isLooseRetained && tooth.numbingGelApplied && !tooth.isExtracted {
            let gelY = tooth.arch == .lower ? drawRect.maxY - 9 : drawRect.minY
            let gelRect = CGRect(x: drawRect.minX, y: gelY, width: drawRect.width, height: 9)
            ctx.fill(Path(roundedRect: gelRect, cornerRadius: 4), with: .color(Color(red: 1.0, green: 0.42, blue: 0.62).opacity(0.65)))
        }

        // 7. Fluoride varnish minty armor glow
        if tooth.fluorideProgress > 0.08 {
            let shieldPath = Path(roundedRect: drawRect.insetBy(dx: -1.5, dy: -1.5), cornerRadius: cornerR + 1.5)
            ctx.stroke(
                shieldPath,
                with: .color(Color(red: 0.18, green: 0.82, blue: 0.72).opacity(0.75 * tooth.fluorideProgress)),
                lineWidth: 2.2
            )
            if tooth.fluorideProgress >= 0.92 {
                let starPt = CGPoint(x: drawRect.maxX - 5, y: drawRect.minY + 6)
                drawMiniSparkle(ctx: &ctx, center: starPt, radius: 4.5, color: Color(red: 0.22, green: 0.84, blue: 0.76))
            }
        }

        // 8. Brushing toothpaste foam bubbles
        if tooth.foamAmount > 0.08 {
            let alpha = min(0.95, tooth.foamAmount)
            let b1 = CGRect(x: drawRect.minX - 2, y: drawRect.midY - 8, width: 12, height: 12)
            let b2 = CGRect(x: drawRect.midX - 2, y: drawRect.midY - 2, width: 13, height: 13)
            let b3 = CGRect(x: drawRect.minX + 3, y: drawRect.midY + 2, width: 10, height: 10)
            ctx.fill(Path(ellipseIn: b1), with: .color(.white.opacity(alpha)))
            ctx.fill(Path(ellipseIn: b2), with: .color(Color(red: 0.92, green: 0.98, blue: 1.0).opacity(alpha)))
            ctx.fill(Path(ellipseIn: b3), with: .color(.white.opacity(alpha * 0.9)))
        }

        // 9. Fresh completion sparkle
        if now - tooth.sparkleTimestamp < 1.8 {
            let starPt = CGPoint(x: drawRect.midX, y: drawRect.midY)
            drawMiniSparkle(ctx: &ctx, center: starPt, radius: 7, color: Color(red: 1.0, green: 0.84, blue: 0.20))
        }
    }

    // MARK: - Particles & Tool Special Effects

    private func drawParticles(ctx: inout GraphicsContext) {
        for p in engine.particles {
            let alpha = max(0, min(1, p.life / p.maxLife))
            let rect = CGRect(x: p.x - p.size * 0.5, y: p.y - p.size * 0.5, width: p.size, height: p.size)
            if p.kind == .sparkle {
                drawMiniSparkle(ctx: &ctx, center: CGPoint(x: p.x, y: p.y), radius: p.size * 0.65, color: p.color.opacity(alpha))
            } else {
                ctx.fill(Path(ellipseIn: rect), with: .color(p.color.opacity(alpha)))
            }
        }
    }

    private func drawActiveToolFX(ctx: inout GraphicsContext, pointer: CGPoint, rects: [CGRect]) {
        switch engine.selectedTool {
        case .curingLight:
            // Cool blue LED curing cone + charge ring
            let glowR: CGFloat = 38
            let glowRect = CGRect(x: pointer.x - glowR, y: pointer.y - glowR, width: glowR * 2, height: glowR * 2)
            ctx.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.22, green: 0.52, blue: 1.0).opacity(0.68),
                        Color(red: 0.22, green: 0.52, blue: 1.0).opacity(0.0)
                    ]),
                    center: pointer,
                    startRadius: 4,
                    endRadius: glowR
                )
            )
            if engine.curingCharge > 0.02 {
                var ring = Path()
                ring.addArc(
                    center: pointer,
                    radius: 26,
                    startAngle: .degrees(-90),
                    endAngle: .degrees(-90 + 360 * engine.curingCharge),
                    clockwise: false
                )
                ctx.stroke(ring, with: .color(.white), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }

        case .xrayScanner:
            // Interactive pediatric mini X-ray lens showing roots, hidden cavities, and permanent tooth buds
            let lensR: CGFloat = 54
            let lensRect = CGRect(x: pointer.x - lensR, y: pointer.y - lensR, width: lensR * 2, height: lensR * 2)
            ctx.fill(Path(ellipseIn: lensRect), with: .color(Color(red: 0.05, green: 0.14, blue: 0.28).opacity(0.84)))

            ctx.drawLayer { layer in
                layer.clip(to: Path(ellipseIn: lensRect))
                for (idx, tooth) in engine.teeth.enumerated() where idx < rects.count {
                    let r = rects[idx]
                    guard r.insetBy(dx: -24, dy: -24).intersects(lensRect) else { continue }
                    // Radiograph crown silhouette
                    layer.fill(Path(roundedRect: r, cornerRadius: 7), with: .color(Color(red: 0.72, green: 0.90, blue: 1.0).opacity(0.72)))
                    // Root outline
                    let rootY = tooth.arch == .upper ? r.minY - 16 : r.maxY
                    let rootRect = CGRect(x: r.midX - r.width * 0.24, y: rootY, width: r.width * 0.48, height: tooth.isLooseRetained ? 8 : 16)
                    layer.fill(Path(roundedRect: rootRect, cornerRadius: 4), with: .color(Color(red: 0.56, green: 0.80, blue: 0.96).opacity(0.55)))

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
            }

            ctx.stroke(Path(ellipseIn: lensRect), with: .color(Color(red: 0.38, green: 0.82, blue: 1.0)), lineWidth: 3)

        default:
            break
        }
    }

    private func toolCursorOverlay(at pointer: CGPoint, in size: CGSize) -> some View {
        let clampedX = min(max(30, pointer.x), size.width - 30)
        let clampedY = max(24, pointer.y - 46)
        return ZStack {
            Circle()
                .fill(engine.selectedTool.tintColor)
                .frame(width: 40, height: 40)
                .shadow(color: engine.selectedTool.tintColor.opacity(0.45), radius: 6, y: 3)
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
