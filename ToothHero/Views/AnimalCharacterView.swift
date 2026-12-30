import SwiftUI

/// Storybook-style 2D vector illustration of all 8 friendly animal patients.
/// Supports live mood reactions (curious, calmOpen, tickled, ouch, sparkling).
struct AnimalCharacterView: View {
    let species: AnimalSpecies
    let mood: PatientMood
    var size: CGFloat = 96

    @State private var isBlinking = false

    var body: some View {
        Canvas { ctx, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let cx = w * 0.5
            let cy = h * 0.54
            let r = min(w, h) * 0.36

            // Soft backdrop glow
            let bgRect = CGRect(x: cx - r * 1.25, y: cy - r * 1.25, width: r * 2.5, height: r * 2.5)
            ctx.fill(Path(ellipseIn: bgRect), with: .color(species.primaryColor.opacity(0.16)))

            // 1. Ears / Spikes behind head
            drawEarsOrCrest(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 2. Main head shape
            let headRect = CGRect(x: cx - r, y: cy - r * 0.92, width: r * 2.0, height: r * 1.88)
            ctx.fill(Path(ellipseIn: headRect), with: .color(species.primaryColor))
            ctx.stroke(Path(ellipseIn: headRect), with: .color(Color.black.opacity(0.08)), lineWidth: max(1.5, r * 0.05))

            // 3. Species-specific facial markings / snout
            drawMarkings(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 4. Rosy cheeks
            let cheekColor = Color(red: 1.0, green: 0.54, blue: 0.62).opacity(mood == .sparkling ? 0.55 : 0.38)
            let cheekW = r * 0.34
            let cheekH = r * 0.20
            ctx.fill(Path(ellipseIn: CGRect(x: cx - r * 0.72, y: cy + r * 0.14, width: cheekW, height: cheekH)), with: .color(cheekColor))
            ctx.fill(Path(ellipseIn: CGRect(x: cx + r * 0.38, y: cy + r * 0.14, width: cheekW, height: cheekH)), with: .color(cheekColor))

            // 5. Eyes reacting to mood & blink
            drawEyes(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 6. Nose & cheerful/expressive mouth
            drawNoseAndMouth(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 7. Sparkling stars when happy/finished
            if mood == .sparkling {
                drawSparkleStar(ctx: &ctx, center: CGPoint(x: cx - r * 0.98, y: cy - r * 0.85), radius: r * 0.18, color: Color(red: 1.0, green: 0.82, blue: 0.20))
                drawSparkleStar(ctx: &ctx, center: CGPoint(x: cx + r * 0.96, y: cy - r * 0.72), radius: r * 0.14, color: Color(red: 0.32, green: 0.82, blue: 0.98))
            }
        }
        .frame(width: size, height: size)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64.random(in: 2_600_000_000...4_800_000_000))
                isBlinking = true
                try? await Task.sleep(nanoseconds: 140_000_000)
                isBlinking = false
            }
        }
    }

    private func drawEarsOrCrest(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        switch species {
        case .dino:
            // Cute rounded yellow dorsal plates on top of head
            for offset in [-0.36, 0.0, 0.36] as [CGFloat] {
                var p = Path()
                let baseX = cx + r * offset
                let baseY = cy - r * 0.85
                p.move(to: CGPoint(x: baseX - r * 0.16, y: baseY + r * 0.10))
                p.addQuadCurve(
                    to: CGPoint(x: baseX + r * 0.16, y: baseY + r * 0.10),
                    control: CGPoint(x: baseX, y: baseY - r * 0.42)
                )
                p.closeSubpath()
                ctx.fill(p, with: .color(species.secondaryColor))
            }

        case .bear, .panda, .hippo:
            let earR = species == .hippo ? r * 0.26 : r * 0.34
            let earColor = species == .panda ? species.secondaryColor : species.primaryColor
            let innerColor = species == .panda ? Color.white.opacity(0.18) : species.secondaryColor
            for side in [-1.0, 1.0] as [CGFloat] {
                let ex = cx + side * r * 0.72
                let ey = cy - r * 0.72
                ctx.fill(Path(ellipseIn: CGRect(x: ex - earR, y: ey - earR, width: earR * 2, height: earR * 2)), with: .color(earColor))
                let inR = earR * 0.56
                ctx.fill(Path(ellipseIn: CGRect(x: ex - inR, y: ey - inR, width: inR * 2, height: inR * 2)), with: .color(innerColor))
            }

        case .bunny:
            for side in [-1.0, 1.0] as [CGFloat] {
                let ex = cx + side * r * 0.42
                let ey = cy - r * 1.12
                let outer = CGRect(x: ex - r * 0.24, y: ey - r * 0.52, width: r * 0.48, height: r * 1.12)
                let inner = CGRect(x: ex - r * 0.13, y: ey - r * 0.38, width: r * 0.26, height: r * 0.84)
                ctx.fill(Path(ellipseIn: outer), with: .color(species.primaryColor))
                ctx.stroke(Path(ellipseIn: outer), with: .color(Color.black.opacity(0.07)), lineWidth: 1.5)
                ctx.fill(Path(ellipseIn: inner), with: .color(species.secondaryColor))
            }

        case .fox, .cat:
            for side in [-1.0, 1.0] as [CGFloat] {
                var ear = Path()
                ear.move(to: CGPoint(x: cx + side * r * 0.30, y: cy - r * 0.78))
                ear.addLine(to: CGPoint(x: cx + side * r * 0.92, y: cy - r * 1.18))
                ear.addLine(to: CGPoint(x: cx + side * r * 0.88, y: cy - r * 0.36))
                ear.closeSubpath()
                ctx.fill(ear, with: .color(species.primaryColor))

                var inner = Path()
                inner.move(to: CGPoint(x: cx + side * r * 0.44, y: cy - r * 0.72))
                inner.addLine(to: CGPoint(x: cx + side * r * 0.82, y: cy - r * 1.00))
                inner.addLine(to: CGPoint(x: cx + side * r * 0.79, y: cy - r * 0.46))
                inner.closeSubpath()
                ctx.fill(inner, with: .color(Color(red: 1.0, green: 0.74, blue: 0.79)))
            }

        case .croc:
            // Friendly eye bumps on top
            for side in [-1.0, 1.0] as [CGFloat] {
                let bx = cx + side * r * 0.44
                let by = cy - r * 0.78
                ctx.fill(Path(ellipseIn: CGRect(x: bx - r * 0.28, y: by - r * 0.24, width: r * 0.56, height: r * 0.48)), with: .color(species.primaryColor))
            }
        }
    }

    private func drawMarkings(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        switch species {
        case .panda:
            for side in [-1.0, 1.0] as [CGFloat] {
                let px = cx + side * r * 0.38
                let py = cy - r * 0.14
                ctx.fill(Path(ellipseIn: CGRect(x: px - r * 0.24, y: py - r * 0.20, width: r * 0.48, height: r * 0.40)), with: .color(species.secondaryColor))
            }

        case .bear, .hippo:
            let snoutRect = CGRect(x: cx - r * 0.48, y: cy + r * 0.05, width: r * 0.96, height: r * 0.68)
            ctx.fill(Path(ellipseIn: snoutRect), with: .color(species.secondaryColor))

        case .fox:
            let belly = CGRect(x: cx - r * 0.70, y: cy + r * 0.12, width: r * 1.40, height: r * 0.76)
            ctx.fill(Path(ellipseIn: belly), with: .color(species.secondaryColor))

        case .cat:
            // Forehead tabby stripes
            for dx in [-0.20, 0.0, 0.20] as [CGFloat] {
                let rect = CGRect(x: cx + r * dx - r * 0.05, y: cy - r * 0.86, width: r * 0.10, height: r * 0.26)
                ctx.fill(Path(roundedRect: rect, cornerRadius: r * 0.05), with: .color(Color(red: 0.78, green: 0.47, blue: 0.14)))
            }

        case .dino, .croc:
            let muzzle = CGRect(x: cx - r * 0.56, y: cy + r * 0.16, width: r * 1.12, height: r * 0.62)
            ctx.fill(Path(ellipseIn: muzzle), with: .color(species.secondaryColor.opacity(0.65)))

        case .bunny:
            break
        }
    }

    private func drawEyes(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let eyeY = cy - r * 0.16
        let eyeOffsetX = r * 0.38
        let eyeR = r * 0.13

        for side in [-1.0, 1.0] as [CGFloat] {
            let ex = cx + side * eyeOffsetX
            if isBlinking || mood == .tickled {
                // Happy closed arcs ^ ^
                var arc = Path()
                arc.move(to: CGPoint(x: ex - eyeR, y: eyeY + eyeR * 0.2))
                arc.addQuadCurve(
                    to: CGPoint(x: ex + eyeR, y: eyeY + eyeR * 0.2),
                    control: CGPoint(x: ex, y: eyeY - eyeR * 1.2)
                )
                ctx.stroke(arc, with: .color(Color(red: 0.16, green: 0.18, blue: 0.24)), style: StrokeStyle(lineWidth: max(2.2, r * 0.08), lineCap: .round))
            } else if mood == .ouch {
                // Gentle squint > <
                var squint = Path()
                if side < 0 {
                    squint.move(to: CGPoint(x: ex - eyeR, y: eyeY - eyeR * 0.6))
                    squint.addLine(to: CGPoint(x: ex + eyeR * 0.7, y: eyeY))
                    squint.addLine(to: CGPoint(x: ex - eyeR, y: eyeY + eyeR * 0.6))
                } else {
                    squint.move(to: CGPoint(x: ex + eyeR, y: eyeY - eyeR * 0.6))
                    squint.addLine(to: CGPoint(x: ex - eyeR * 0.7, y: eyeY))
                    squint.addLine(to: CGPoint(x: ex + eyeR, y: eyeY + eyeR * 0.6))
                }
                ctx.stroke(squint, with: .color(Color(red: 0.18, green: 0.20, blue: 0.26)), style: StrokeStyle(lineWidth: max(2.2, r * 0.08), lineCap: .round, lineJoin: .round))
            } else {
                // Bright round eyes with catchlights
                let pupilColor = species == .panda ? Color.white : Color(red: 0.14, green: 0.16, blue: 0.22)
                let innerDot = species == .panda ? Color(red: 0.14, green: 0.16, blue: 0.22) : Color.white

                ctx.fill(Path(ellipseIn: CGRect(x: ex - eyeR, y: eyeY - eyeR, width: eyeR * 2, height: eyeR * 2)), with: .color(pupilColor))
                if species == .panda {
                    let pR = eyeR * 0.65
                    ctx.fill(Path(ellipseIn: CGRect(x: ex - pR, y: eyeY - pR, width: pR * 2, height: pR * 2)), with: .color(innerDot))
                    let hi = eyeR * 0.28
                    ctx.fill(Path(ellipseIn: CGRect(x: ex - eyeR * 0.35, y: eyeY - eyeR * 0.45, width: hi, height: hi)), with: .color(.white))
                } else {
                    let hi = eyeR * 0.62
                    ctx.fill(Path(ellipseIn: CGRect(x: ex - eyeR * 0.42, y: eyeY - eyeR * 0.56, width: hi, height: hi)), with: .color(innerDot))
                }
            }
        }
    }

    private func drawNoseAndMouth(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        // Cute small nose
        let noseColor = species == .bunny ? Color(red: 0.94, green: 0.46, blue: 0.60) : Color(red: 0.24, green: 0.22, blue: 0.26)
        ctx.fill(Path(ellipseIn: CGRect(x: cx - r * 0.13, y: cy + r * 0.08, width: r * 0.26, height: r * 0.17)), with: .color(noseColor))

        let strokeColor = Color(red: 0.24, green: 0.22, blue: 0.26)
        let mouthY = cy + r * 0.42

        switch mood {
        case .calmOpen:
            // Friendly open "Ahh" mouth showing ready for checkup
            let mRect = CGRect(x: cx - r * 0.24, y: mouthY - r * 0.10, width: r * 0.48, height: r * 0.30)
            ctx.fill(Path(ellipseIn: mRect), with: .color(Color(red: 0.88, green: 0.38, blue: 0.46)))
            let tongue = CGRect(x: cx - r * 0.15, y: mouthY + r * 0.04, width: r * 0.30, height: r * 0.14)
            ctx.fill(Path(ellipseIn: tongue), with: .color(Color(red: 0.98, green: 0.62, blue: 0.68)))

        case .ouch:
            var wave = Path()
            wave.move(to: CGPoint(x: cx - r * 0.20, y: mouthY + r * 0.06))
            wave.addQuadCurve(to: CGPoint(x: cx + r * 0.20, y: mouthY + r * 0.06), control: CGPoint(x: cx, y: mouthY - r * 0.12))
            ctx.stroke(wave, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.0, r * 0.07), lineCap: .round))

        case .sparkling, .tickled, .curious:
            // Big bright toothy smile
            var smile = Path()
            smile.move(to: CGPoint(x: cx - r * 0.28, y: mouthY - r * 0.02))
            smile.addQuadCurve(to: CGPoint(x: cx + r * 0.28, y: mouthY - r * 0.02), control: CGPoint(x: cx, y: mouthY + r * 0.34))
            ctx.stroke(smile, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.2, r * 0.075), lineCap: .round))
            if mood == .sparkling {
                let teethRect = CGRect(x: cx - r * 0.16, y: mouthY + r * 0.01, width: r * 0.32, height: r * 0.10)
                ctx.fill(Path(roundedRect: teethRect, cornerRadius: 3), with: .color(.white))
            }
        }
    }

    private func drawSparkleStar(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        var star = Path()
        for i in 0..<8 {
            let angle = CGFloat(i) * .pi / 4.0
            let rad = (i % 2 == 0) ? radius : radius * 0.36
            let pt = CGPoint(x: center.x + cos(angle) * rad, y: center.y + sin(angle) * rad)
            if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
        }
        star.closeSubpath()
        ctx.fill(star, with: .color(color))
    }
}
