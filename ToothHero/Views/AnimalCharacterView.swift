import SwiftUI
import UIKit

/// Pixar / Toca Boca 3D-clay storybook animal portrait view.
/// Renders bundled 512x512 3D clay portraits for Dino, Bear, Bunny, and Croc,
/// and matching richly shaded 3D-clay studio illustrations for Hippo, Fox, Cat, and Panda,
/// framed inside a glossy clay medallion with gentle breathing and live mood indicators.
struct AnimalCharacterView: View {
    let species: AnimalSpecies
    let mood: PatientMood
    var size: CGFloat = 96

    @State private var isBlinking = false
    @State private var isBreathing = false
    @State private var sparklePulse = false

    private var medallionRadius: CGFloat { size * 0.30 }
    private var medallionShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: medallionRadius, style: .continuous)
    }

    var body: some View {
        ZStack {
            // Soft outer storybook aura halo
            medallionShape
                .fill(
                    RadialGradient(
                        colors: [
                            species.studioBackdropColor.opacity(mood == .sparkling ? 0.72 : 0.42),
                            species.primaryColor.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: size * 0.25,
                        endRadius: size * 0.64
                    )
                )
                .frame(width: size * 1.12, height: size * 1.12)

            // Main glossy clay medallion portrait
            portraitContent
                .frame(width: size, height: size)
                .clipShape(medallionShape)
                .overlay(
                    // Subtle glossy studio top-left reflection crescent
                    medallionShape
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.28),
                                    Color.white.opacity(0.04),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .center
                            )
                        )
                        .allowsHitTesting(false)
                )
                .overlay(
                    // Soft 3D clay rim highlight bezel
                    medallionShape
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.95),
                                    mood == .sparkling
                                        ? Color(red: 1.0, green: 0.84, blue: 0.30).opacity(0.85)
                                        : species.primaryColor.opacity(0.42)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(2.0, size * 0.032)
                        )
                )
                .shadow(color: species.accentBadgeColor.opacity(0.22), radius: size * 0.10, x: 0, y: size * 0.05)
                .shadow(color: Color.black.opacity(0.06), radius: size * 0.04, x: 0, y: 2)
                .scaleEffect(currentScale)
                .rotationEffect(.degrees(currentRotation))
                .offset(y: isBreathing ? -max(1.0, size * 0.018) : 0.8)

            // Animated mood indicator overlay
            moodIndicatorOverlay
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
            withAnimation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true)) {
                sparklePulse = true
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64.random(in: 2_600_000_000...4_800_000_000))
                isBlinking = true
                try? await Task.sleep(nanoseconds: 140_000_000)
                isBlinking = false
            }
        }
    }

    private var currentScale: CGFloat {
        switch mood {
        case .sparkling:
            return isBreathing ? 1.045 : 0.995
        case .tickled:
            return isBreathing ? 1.04 : 0.985
        case .ouch:
            return 0.97
        case .curious, .calmOpen:
            return isBreathing ? 1.024 : 0.995
        }
    }

    private var currentRotation: Double {
        switch mood {
        case .ouch:
            return sparklePulse ? -3.0 : 3.0
        case .tickled:
            return sparklePulse ? 2.2 : -2.2
        default:
            return 0
        }
    }

    @ViewBuilder
    private var portraitContent: some View {
        if let assetName = species.portraitAssetName, UIImage(named: assetName) != nil {
            Image(assetName)
                .resizable()
                .interpolation(.high)
                .scaledToFill()
        } else {
            proceduralClayPortrait
        }
    }

    // MARK: - Live Animated Mood Overlay

    @ViewBuilder
    private var moodIndicatorOverlay: some View {
        switch mood {
        case .sparkling:
            ZStack {
                storybookStar(radius: size * 0.125, color: Color(red: 1.0, green: 0.82, blue: 0.18))
                    .offset(x: -size * 0.41, y: -size * 0.40)
                    .scaleEffect(sparklePulse ? 1.18 : 0.84)
                    .rotationEffect(.degrees(sparklePulse ? 14 : -10))

                storybookStar(radius: size * 0.095, color: Color(red: 0.28, green: 0.84, blue: 0.98))
                    .offset(x: size * 0.42, y: -size * 0.34)
                    .scaleEffect(sparklePulse ? 0.86 : 1.16)
                    .rotationEffect(.degrees(sparklePulse ? -12 : 16))

                storybookStar(radius: size * 0.075, color: Color(red: 1.0, green: 0.62, blue: 0.78))
                    .offset(x: size * 0.38, y: size * 0.36)
                    .scaleEffect(sparklePulse ? 1.15 : 0.80)
            }
            .allowsHitTesting(false)

        case .curious:
            // Cute soft sky-blue nervous sweat drop before treatment
            sweatDropBadge(size: size * 0.22)
                .offset(x: size * 0.37, y: -size * 0.35 + (sparklePulse ? 1.6 : -1.2))
                .allowsHitTesting(false)

        case .ouch:
            // Expressive sweat drop + gentle alert bubble
            sweatDropBadge(size: size * 0.25)
                .offset(x: size * 0.38, y: -size * 0.36 + (sparklePulse ? 2.4 : -1.4))
                .allowsHitTesting(false)

        case .tickled:
            ZStack {
                storybookStar(radius: size * 0.095, color: Color(red: 1.0, green: 0.56, blue: 0.72))
                    .offset(x: size * 0.40, y: -size * 0.36)
                    .scaleEffect(sparklePulse ? 1.16 : 0.85)
                storybookStar(radius: size * 0.07, color: Color(red: 1.0, green: 0.84, blue: 0.25))
                    .offset(x: -size * 0.39, y: -size * 0.32)
                    .scaleEffect(sparklePulse ? 0.85 : 1.14)
            }
            .allowsHitTesting(false)

        case .calmOpen:
            EmptyView()
        }
    }

    private func sweatDropBadge(size dropSize: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.92))
                .frame(width: dropSize * 1.12, height: dropSize * 1.12)
                .shadow(color: Color(red: 0.20, green: 0.60, blue: 0.92).opacity(0.28), radius: 3, y: 1.5)
            Image(systemName: "drop.fill")
                .font(.system(size: dropSize * 0.62, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.56, green: 0.88, blue: 1.0),
                            Color(red: 0.20, green: 0.62, blue: 0.96)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }

    private func storybookStar(radius: CGFloat, color: Color) -> some View {
        Canvas { ctx, cSize in
            let center = CGPoint(x: cSize.width * 0.5, y: cSize.height * 0.5)
            var star = Path()
            for i in 0..<8 {
                let angle = CGFloat(i) * .pi / 4.0
                let rad = (i % 2 == 0) ? radius : radius * 0.34
                let pt = CGPoint(x: center.x + cos(angle) * rad, y: center.y + sin(angle) * rad)
                if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
            }
            star.closeSubpath()
            ctx.fill(star, with: .color(color))
            ctx.stroke(star, with: .color(.white.opacity(0.85)), lineWidth: max(0.8, radius * 0.12))
        }
        .frame(width: radius * 2.4, height: radius * 2.4)
        .shadow(color: color.opacity(0.45), radius: 3, y: 1)
    }

    // MARK: - Richly Shaded 3D-Clay Studio Portraits (Hippo, Fox, Cat, Panda & Fallback)

    private var proceduralClayPortrait: some View {
        Canvas { ctx, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let cx = w * 0.5
            let cy = h * 0.50
            let r = min(w, h) * 0.33

            // 1. Soft pastel radial studio backdrop (matches the 4 Pixar clay JPGs!)
            ctx.fill(
                Path(CGRect(origin: .zero, size: canvasSize)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color.white,
                        species.studioBackdropColor.opacity(0.55),
                        species.studioBackdropColor
                    ]),
                    center: CGPoint(x: cx, y: h * 0.44),
                    startRadius: w * 0.04,
                    endRadius: w * 0.78
                )
            )

            // 2. Cute rounded 3D shoulders emerging from bottom of frame
            drawClayShoulders(ctx: &ctx, w: w, h: h, cx: cx, cy: cy, r: r)

            // 3. Species-specific 3D clay ears behind head
            drawClayEars(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 4. Cast shadow from head onto shoulders
            let neckShadow = CGRect(x: cx - r * 0.72, y: cy + r * 0.76, width: r * 1.44, height: r * 0.36)
            ctx.fill(
                Path(ellipseIn: neckShadow),
                with: .radialGradient(
                    Gradient(colors: [Color.black.opacity(0.18), Color.clear]),
                    center: CGPoint(x: cx, y: cy + r * 0.92),
                    startRadius: 2,
                    endRadius: r * 0.74
                )
            )

            // 5. Main 3D sculpted head with spherical radial clay lighting
            drawClayHead(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 6. Species-specific markings, cheek fluff, snouts & whiskers
            drawSpeciesFeatures(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 7. Airbrushed rosy clay cheeks
            drawRosyCheeks(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 8. Glossy twin-catchlight Pixar eyes + soft eyebrows
            drawGlossyEyes(ctx: &ctx, cx: cx, cy: cy, r: r)

            // 9. Sculpted 3D nose & expressive smile
            drawClayNoseAndMouth(ctx: &ctx, cx: cx, cy: cy, r: r)
        }
    }

    private func drawClayShoulders(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let bodyRect = CGRect(x: cx - r * 0.88, y: cy + r * 0.72, width: r * 1.76, height: r * 1.28)
        let bodyLight: Color
        let bodyMid: Color
        let bodyShadow: Color

        switch species {
        case .hippo:
            bodyLight = Color(red: 0.78, green: 0.76, blue: 0.96)
            bodyMid = Color(red: 0.64, green: 0.61, blue: 0.87)
            bodyShadow = Color(red: 0.48, green: 0.45, blue: 0.72)
        case .fox:
            bodyLight = Color(red: 0.99, green: 0.68, blue: 0.36)
            bodyMid = Color(red: 0.92, green: 0.50, blue: 0.22)
            bodyShadow = Color(red: 0.72, green: 0.34, blue: 0.14)
        case .cat:
            bodyLight = Color(red: 1.0, green: 0.97, blue: 0.90)
            bodyMid = Color(red: 0.96, green: 0.90, blue: 0.78)
            bodyShadow = Color(red: 0.82, green: 0.74, blue: 0.62)
        case .panda:
            bodyLight = Color(red: 0.30, green: 0.32, blue: 0.37)
            bodyMid = Color(red: 0.18, green: 0.20, blue: 0.24)
            bodyShadow = Color(red: 0.10, green: 0.11, blue: 0.14)
        default:
            bodyLight = species.primaryColor.opacity(0.95)
            bodyMid = species.primaryColor
            bodyShadow = species.accentBadgeColor
        }

        ctx.fill(
            Path(ellipseIn: bodyRect),
            with: .radialGradient(
                Gradient(colors: [bodyLight, bodyMid, bodyShadow]),
                center: CGPoint(x: cx - r * 0.22, y: cy + r * 0.92),
                startRadius: r * 0.08,
                endRadius: r * 1.15
            )
        )

        // Belly / chest tuft patch
        switch species {
        case .fox:
            var chest = Path()
            chest.move(to: CGPoint(x: cx - r * 0.42, y: cy + r * 0.82))
            chest.addQuadCurve(to: CGPoint(x: cx, y: cy + r * 1.50), control: CGPoint(x: cx - r * 0.34, y: cy + r * 1.32))
            chest.addQuadCurve(to: CGPoint(x: cx + r * 0.42, y: cy + r * 0.82), control: CGPoint(x: cx + r * 0.34, y: cy + r * 1.32))
            chest.closeSubpath()
            ctx.fill(
                chest,
                with: .linearGradient(
                    Gradient(colors: [Color(red: 1.0, green: 0.99, blue: 0.96), Color(red: 0.93, green: 0.89, blue: 0.84)]),
                    startPoint: CGPoint(x: cx, y: cy + r * 0.82),
                    endPoint: CGPoint(x: cx, y: cy + r * 1.50)
                )
            )

        case .panda:
            let bellyRect = CGRect(x: cx - r * 0.46, y: cy + r * 0.96, width: r * 0.92, height: r * 0.80)
            ctx.fill(
                Path(ellipseIn: bellyRect),
                with: .radialGradient(
                    Gradient(colors: [Color.white, Color(red: 0.88, green: 0.90, blue: 0.93)]),
                    center: CGPoint(x: cx - r * 0.10, y: cy + r * 1.12),
                    startRadius: 2,
                    endRadius: r * 0.56
                )
            )

        case .hippo:
            let bellyRect = CGRect(x: cx - r * 0.44, y: cy + r * 0.98, width: r * 0.88, height: r * 0.72)
            ctx.fill(Path(ellipseIn: bellyRect), with: .color(Color(red: 0.88, green: 0.86, blue: 0.98).opacity(0.72)))

        case .cat:
            // Cute ginger calico spot on left shoulder
            let spot = CGRect(x: cx - r * 0.72, y: cy + r * 1.00, width: r * 0.48, height: r * 0.44)
            ctx.fill(Path(ellipseIn: spot), with: .color(Color(red: 0.93, green: 0.58, blue: 0.24).opacity(0.85)))

        default:
            break
        }
    }

    private func drawClayEars(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        switch species {
        case .hippo:
            // Tiny adorable hippo ears tucked high on the sides
            for side in [-1.0, 1.0] as [CGFloat] {
                let ex = cx + side * r * 0.76
                let ey = cy - r * 0.72
                let outer = CGRect(x: ex - r * 0.25, y: ey - r * 0.29, width: r * 0.50, height: r * 0.58)
                ctx.fill(
                    Path(ellipseIn: outer),
                    with: .radialGradient(
                        Gradient(colors: [
                            Color(red: 0.82, green: 0.80, blue: 0.98),
                            Color(red: 0.62, green: 0.59, blue: 0.86),
                            Color(red: 0.48, green: 0.45, blue: 0.73)
                        ]),
                        center: CGPoint(x: ex - r * 0.06, y: ey - r * 0.10),
                        startRadius: 2,
                        endRadius: r * 0.34
                    )
                )
                let inner = CGRect(x: ex - r * 0.13, y: ey - r * 0.16, width: r * 0.26, height: r * 0.32)
                ctx.fill(
                    Path(ellipseIn: inner),
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 0.98, green: 0.76, blue: 0.84), Color(red: 0.85, green: 0.58, blue: 0.70)]),
                        startPoint: CGPoint(x: ex, y: ey - r * 0.16),
                        endPoint: CGPoint(x: ex, y: ey + r * 0.16)
                    )
                )
            }

        case .fox:
            // Iconic large pointed fox ears with dark espresso tips & creamy fluff inside
            for side in [-1.0, 1.0] as [CGFloat] {
                var ear = Path()
                ear.move(to: CGPoint(x: cx + side * r * 0.24, y: cy - r * 0.66))
                ear.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.96, y: cy - r * 1.24),
                    control: CGPoint(x: cx + side * r * 0.52, y: cy - r * 1.16)
                )
                ear.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.86, y: cy - r * 0.20),
                    control: CGPoint(x: cx + side * r * 1.04, y: cy - r * 0.70)
                )
                ear.closeSubpath()

                ctx.fill(
                    ear,
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.24, green: 0.18, blue: 0.17), // Dark iconic fox ear tip
                            Color(red: 0.94, green: 0.52, blue: 0.22),
                            Color(red: 0.80, green: 0.40, blue: 0.16)
                        ]),
                        startPoint: CGPoint(x: cx + side * r * 0.96, y: cy - r * 1.24),
                        endPoint: CGPoint(x: cx + side * r * 0.50, y: cy - r * 0.45)
                    )
                )

                // Soft warm cream-peach inner ear triangle
                var inner = Path()
                inner.move(to: CGPoint(x: cx + side * r * 0.40, y: cy - r * 0.62))
                inner.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.84, y: cy - r * 1.00),
                    control: CGPoint(x: cx + side * r * 0.58, y: cy - r * 0.96)
                )
                inner.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.76, y: cy - r * 0.34),
                    control: CGPoint(x: cx + side * r * 0.88, y: cy - r * 0.66)
                )
                inner.closeSubpath()
                ctx.fill(
                    inner,
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.88), Color(red: 0.96, green: 0.76, blue: 0.68)]),
                        startPoint: CGPoint(x: cx + side * r * 0.65, y: cy - r * 0.96),
                        endPoint: CGPoint(x: cx + side * r * 0.60, y: cy - r * 0.36)
                    )
                )
            }

        case .cat:
            // Perky triangular calico cat ears (left ginger-caramel, right rich cocoa-charcoal!)
            for side in [-1.0, 1.0] as [CGFloat] {
                var ear = Path()
                ear.move(to: CGPoint(x: cx + side * r * 0.24, y: cy - r * 0.66))
                ear.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.84, y: cy - r * 1.14),
                    control: CGPoint(x: cx + side * r * 0.48, y: cy - r * 1.08)
                )
                ear.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.88, y: cy - r * 0.24),
                    control: CGPoint(x: cx + side * r * 0.96, y: cy - r * 0.66)
                )
                ear.closeSubpath()

                let topColor = side < 0 ? Color(red: 0.97, green: 0.68, blue: 0.34) : Color(red: 0.38, green: 0.30, blue: 0.28)
                let baseColor = side < 0 ? Color(red: 0.84, green: 0.48, blue: 0.18) : Color(red: 0.24, green: 0.19, blue: 0.18)
                ctx.fill(
                    ear,
                    with: .linearGradient(
                        Gradient(colors: [topColor, baseColor]),
                        startPoint: CGPoint(x: cx + side * r * 0.72, y: cy - r * 1.14),
                        endPoint: CGPoint(x: cx + side * r * 0.56, y: cy - r * 0.28)
                    )
                )

                var inner = Path()
                inner.move(to: CGPoint(x: cx + side * r * 0.38, y: cy - r * 0.62))
                inner.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.74, y: cy - r * 0.94),
                    control: CGPoint(x: cx + side * r * 0.54, y: cy - r * 0.90)
                )
                inner.addQuadCurve(
                    to: CGPoint(x: cx + side * r * 0.76, y: cy - r * 0.36),
                    control: CGPoint(x: cx + side * r * 0.82, y: cy - r * 0.64)
                )
                inner.closeSubpath()
                ctx.fill(
                    inner,
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.82, blue: 0.86), Color(red: 0.94, green: 0.62, blue: 0.70)]),
                        startPoint: CGPoint(x: cx + side * r * 0.64, y: cy - r * 0.94),
                        endPoint: CGPoint(x: cx + side * r * 0.58, y: cy - r * 0.36)
                    )
                )
            }

        case .panda:
            // Iconic plush round black panda ears with soft charcoal studio specular highlight
            for side in [-1.0, 1.0] as [CGFloat] {
                let ex = cx + side * r * 0.70
                let ey = cy - r * 0.72
                let earR = r * 0.35
                let earRect = CGRect(x: ex - earR, y: ey - earR, width: earR * 2, height: earR * 2)
                ctx.fill(
                    Path(ellipseIn: earRect),
                    with: .radialGradient(
                        Gradient(colors: [
                            Color(red: 0.38, green: 0.40, blue: 0.46),
                            Color(red: 0.19, green: 0.21, blue: 0.25),
                            Color(red: 0.10, green: 0.11, blue: 0.14)
                        ]),
                        center: CGPoint(x: ex - earR * 0.28, y: ey - earR * 0.30),
                        startRadius: 2,
                        endRadius: earR * 1.18
                    )
                )
            }

        default:
            // Fallback round ears
            for side in [-1.0, 1.0] as [CGFloat] {
                let ex = cx + side * r * 0.70
                let ey = cy - r * 0.72
                let earR = r * 0.32
                ctx.fill(Path(ellipseIn: CGRect(x: ex - earR, y: ey - earR, width: earR * 2, height: earR * 2)), with: .color(species.primaryColor))
            }
        }
    }

    private func drawClayHead(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let headRect: CGRect
        let headLight: Color
        let headMid: Color
        let headShadow: Color

        switch species {
        case .hippo:
            headRect = CGRect(x: cx - r * 0.94, y: cy - r * 0.90, width: r * 1.88, height: r * 1.72)
            headLight = Color(red: 0.84, green: 0.82, blue: 0.99)
            headMid = Color(red: 0.67, green: 0.65, blue: 0.90)
            headShadow = Color(red: 0.49, green: 0.46, blue: 0.76)

        case .fox:
            headRect = CGRect(x: cx - r * 1.02, y: cy - r * 0.84, width: r * 2.04, height: r * 1.66)
            headLight = Color(red: 1.0, green: 0.72, blue: 0.40)
            headMid = Color(red: 0.95, green: 0.54, blue: 0.24)
            headShadow = Color(red: 0.75, green: 0.35, blue: 0.14)

        case .cat:
            headRect = CGRect(x: cx - r * 1.00, y: cy - r * 0.86, width: r * 2.00, height: r * 1.74)
            headLight = Color(red: 1.0, green: 0.99, blue: 0.95)
            headMid = Color(red: 0.98, green: 0.94, blue: 0.86)
            headShadow = Color(red: 0.85, green: 0.78, blue: 0.68)

        case .panda:
            headRect = CGRect(x: cx - r * 1.02, y: cy - r * 0.88, width: r * 2.04, height: r * 1.78)
            headLight = Color.white
            headMid = Color(red: 0.96, green: 0.97, blue: 0.99)
            headShadow = Color(red: 0.80, green: 0.83, blue: 0.88)

        default:
            headRect = CGRect(x: cx - r, y: cy - r * 0.88, width: r * 2.0, height: r * 1.80)
            headLight = species.primaryColor.opacity(0.85)
            headMid = species.primaryColor
            headShadow = species.accentBadgeColor
        }

        let headPath = Path(ellipseIn: headRect)
        ctx.fill(
            headPath,
            with: .radialGradient(
                Gradient(colors: [headLight, headMid, headShadow]),
                center: CGPoint(x: cx - r * 0.28, y: cy - r * 0.34),
                startRadius: r * 0.08,
                endRadius: r * 1.32
            )
        )

        // Soft top-center clay specular sheen
        let crownGloss = CGRect(x: cx - r * 0.44, y: headRect.minY + r * 0.12, width: r * 0.78, height: r * 0.30)
        ctx.fill(
            Path(ellipseIn: crownGloss),
            with: .radialGradient(
                Gradient(colors: [Color.white.opacity(0.32), Color.clear]),
                center: CGPoint(x: crownGloss.midX, y: crownGloss.midY),
                startRadius: 2,
                endRadius: r * 0.42
            )
        )
    }

    private func drawSpeciesFeatures(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        switch species {
        case .hippo:
            // Soft cast shadow underneath the big pillowy hippo snout
            let snoutShadow = CGRect(x: cx - r * 0.96, y: cy + r * 0.14, width: r * 1.92, height: r * 0.92)
            ctx.fill(
                Path(ellipseIn: snoutShadow),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.36, green: 0.32, blue: 0.62).opacity(0.26), Color.clear]),
                    center: CGPoint(x: cx, y: cy + r * 0.60),
                    startRadius: r * 0.25,
                    endRadius: r * 0.96
                )
            )

            // Iconic WIDE pillowy 3D hippo snout
            let snoutRect = CGRect(x: cx - r * 1.00, y: cy + r * 0.02, width: r * 2.00, height: r * 0.90)
            let snoutPath = Path(roundedRect: snoutRect, cornerRadius: r * 0.44)
            ctx.fill(
                snoutPath,
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.94, green: 0.92, blue: 1.0),
                        Color(red: 0.80, green: 0.77, blue: 0.96),
                        Color(red: 0.62, green: 0.59, blue: 0.84)
                    ]),
                    center: CGPoint(x: cx - r * 0.24, y: cy + r * 0.22),
                    startRadius: r * 0.06,
                    endRadius: r * 1.08
                )
            )

            // Prominent cute wide-set hippo nostrils with inner 3D depth
            for side in [-1.0, 1.0] as [CGFloat] {
                let nx = cx + side * r * 0.40
                let ny = cy + r * 0.30
                let rimRect = CGRect(x: nx - r * 0.14, y: ny - r * 0.10, width: r * 0.28, height: r * 0.20)
                ctx.fill(Path(ellipseIn: rimRect), with: .color(Color.white.opacity(0.32)))
                let holeRect = CGRect(x: nx - r * 0.11, y: ny - r * 0.075, width: r * 0.22, height: r * 0.15)
                ctx.fill(
                    Path(ellipseIn: holeRect),
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 0.34, green: 0.30, blue: 0.56), Color(red: 0.50, green: 0.46, blue: 0.74)]),
                        startPoint: CGPoint(x: nx, y: ny - r * 0.08),
                        endPoint: CGPoint(x: nx, y: ny + r * 0.08)
                    )
                )
            }

        case .fox:
            // Lush fluffy white fox cheek tufts sweeping across lower cheeks
            var cheekFluff = Path()
            cheekFluff.move(to: CGPoint(x: cx - r * 1.08, y: cy + r * 0.12))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx - r * 0.56, y: cy + r * 0.10), control: CGPoint(x: cx - r * 0.84, y: cy - r * 0.04))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx, y: cy + r * 0.06), control: CGPoint(x: cx - r * 0.26, y: cy + r * 0.22))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx + r * 0.56, y: cy + r * 0.10), control: CGPoint(x: cx + r * 0.26, y: cy + r * 0.22))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx + r * 1.08, y: cy + r * 0.12), control: CGPoint(x: cx + r * 0.84, y: cy - r * 0.04))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx + r * 0.78, y: cy + r * 0.62), control: CGPoint(x: cx + r * 1.08, y: cy + r * 0.42))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx, y: cy + r * 0.84), control: CGPoint(x: cx + r * 0.44, y: cy + r * 0.88))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx - r * 0.78, y: cy + r * 0.62), control: CGPoint(x: cx - r * 0.44, y: cy + r * 0.88))
            cheekFluff.addQuadCurve(to: CGPoint(x: cx - r * 1.08, y: cy + r * 0.12), control: CGPoint(x: cx - r * 1.08, y: cy + r * 0.42))
            cheekFluff.closeSubpath()

            ctx.fill(
                cheekFluff,
                with: .radialGradient(
                    Gradient(colors: [
                        Color.white,
                        Color(red: 0.99, green: 0.96, blue: 0.91),
                        Color(red: 0.90, green: 0.84, blue: 0.76)
                    ]),
                    center: CGPoint(x: cx - r * 0.14, y: cy + r * 0.28),
                    startRadius: r * 0.08,
                    endRadius: r * 1.02
                )
            )

            // Sculpted tapered orange snout bridge down to the pointed fox nose
            var bridge = Path()
            bridge.move(to: CGPoint(x: cx - r * 0.24, y: cy - r * 0.08))
            bridge.addLine(to: CGPoint(x: cx + r * 0.24, y: cy - r * 0.08))
            bridge.addQuadCurve(to: CGPoint(x: cx, y: cy + r * 0.34), control: CGPoint(x: cx + r * 0.14, y: cy + r * 0.22))
            bridge.addQuadCurve(to: CGPoint(x: cx - r * 0.24, y: cy - r * 0.08), control: CGPoint(x: cx - r * 0.14, y: cy + r * 0.22))
            bridge.closeSubpath()
            ctx.fill(
                bridge,
                with: .linearGradient(
                    Gradient(colors: [Color(red: 0.98, green: 0.62, blue: 0.30), Color(red: 0.92, green: 0.48, blue: 0.20)]),
                    startPoint: CGPoint(x: cx, y: cy - r * 0.10),
                    endPoint: CGPoint(x: cx, y: cy + r * 0.34)
                )
            )

        case .cat:
            // Clipped asymmetrical tri-color calico patches on the creamy cat head!
            let headClip = Path(ellipseIn: CGRect(x: cx - r * 1.00, y: cy - r * 0.86, width: r * 2.00, height: r * 1.74))
            ctx.drawLayer { layer in
                layer.clip(to: headClip)
                // Warm ginger-caramel patch over upper-left brow
                let gingerPatch = CGRect(x: cx - r * 1.12, y: cy - r * 1.06, width: r * 1.14, height: r * 0.86)
                layer.fill(
                    Path(ellipseIn: gingerPatch),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.98, green: 0.68, blue: 0.32), Color(red: 0.86, green: 0.48, blue: 0.16)]),
                        center: CGPoint(x: cx - r * 0.56, y: cy - r * 0.66),
                        startRadius: 2,
                        endRadius: r * 0.68
                    )
                )
                // Rich warm-charcoal cocoa patch over upper-right brow
                let cocoaPatch = CGRect(x: cx + r * 0.12, y: cy - r * 1.02, width: r * 1.02, height: r * 0.78)
                layer.fill(
                    Path(ellipseIn: cocoaPatch),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.38, green: 0.31, blue: 0.29), Color(red: 0.24, green: 0.19, blue: 0.18)]),
                        center: CGPoint(x: cx + r * 0.56, y: cy - r * 0.66),
                        startRadius: 2,
                        endRadius: r * 0.60
                    )
                )
                // Cute tiny warm-ginger cheek freckle patch on lower-right
                let cheekPatch = CGRect(x: cx + r * 0.54, y: cy + r * 0.22, width: r * 0.58, height: r * 0.50)
                layer.fill(Path(ellipseIn: cheekPatch), with: .color(Color(red: 0.96, green: 0.66, blue: 0.32).opacity(0.62)))
            }

            // Soft plump cat muzzle pads ("peanut" cheeks)
            for side in [-1.0, 1.0] as [CGFloat] {
                let padRect = CGRect(x: cx + side * r * 0.18 - r * 0.22, y: cy + r * 0.16, width: r * 0.44, height: r * 0.32)
                ctx.fill(
                    Path(ellipseIn: padRect),
                    with: .radialGradient(
                        Gradient(colors: [Color.white, Color(red: 0.96, green: 0.91, blue: 0.84)]),
                        center: CGPoint(x: padRect.midX, y: padRect.minY + r * 0.08),
                        startRadius: 1,
                        endRadius: r * 0.26
                    )
                )
            }

            // Crisp delicate cat whiskers (3 curved strokes per side!)
            let whiskerColor = Color(red: 0.42, green: 0.34, blue: 0.30).opacity(0.65)
            for side in [-1.0, 1.0] as [CGFloat] {
                for (i, dy) in [-0.04, 0.10, 0.24].enumerated() {
                    var wPath = Path()
                    let startX = cx + side * r * 0.62
                    let startY = cy + r * (0.20 + CGFloat(dy))
                    let endX = cx + side * r * 1.16
                    let endY = startY + CGFloat(i - 1) * r * 0.09
                    wPath.move(to: CGPoint(x: startX, y: startY))
                    wPath.addQuadCurve(
                        to: CGPoint(x: endX, y: endY),
                        control: CGPoint(x: (startX + endX) * 0.5, y: startY - r * 0.04)
                    )
                    ctx.stroke(wPath, with: .color(whiskerColor), style: StrokeStyle(lineWidth: max(1.3, r * 0.042), lineCap: .round))
                }
            }

        case .panda:
            // Iconic tilted oval black panda eye patches!
            for side in [-1.0, 1.0] as [CGFloat] {
                let px = cx + side * r * 0.41
                let py = cy - r * 0.10
                ctx.drawLayer { layer in
                    layer.translateBy(x: px, y: py)
                    layer.rotate(by: .degrees(Double(side * -18)))
                    let patchRect = CGRect(x: -r * 0.30, y: -r * 0.24, width: r * 0.60, height: r * 0.48)
                    layer.fill(
                        Path(ellipseIn: patchRect),
                        with: .radialGradient(
                            Gradient(colors: [
                                Color(red: 0.28, green: 0.30, blue: 0.36),
                                Color(red: 0.14, green: 0.16, blue: 0.20)
                            ]),
                            center: CGPoint(x: -r * 0.06, y: -r * 0.08),
                            startRadius: 2,
                            endRadius: r * 0.34
                        )
                    )
                }
            }

            // Plump cream panda muzzle pillow
            let muzzleRect = CGRect(x: cx - r * 0.34, y: cy + r * 0.10, width: r * 0.68, height: r * 0.44)
            ctx.fill(
                Path(ellipseIn: muzzleRect),
                with: .radialGradient(
                    Gradient(colors: [Color.white, Color(red: 0.92, green: 0.93, blue: 0.96)]),
                    center: CGPoint(x: cx, y: cy + r * 0.22),
                    startRadius: 2,
                    endRadius: r * 0.36
                )
            )

        default:
            break
        }
    }

    private func drawRosyCheeks(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let cheekY: CGFloat = species == .hippo ? cy + r * 0.10 : cy + r * 0.22
        let cheekOffsetX: CGFloat = species == .hippo ? r * 0.68 : r * 0.64
        let cheekR = r * 0.28
        let opacity = mood == .sparkling ? 0.54 : 0.40

        for side in [-1.0, 1.0] as [CGFloat] {
            let chX = cx + side * cheekOffsetX
            let rect = CGRect(x: chX - cheekR, y: cheekY - cheekR * 0.72, width: cheekR * 2, height: cheekR * 1.44)
            ctx.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 1.0, green: 0.52, blue: 0.60).opacity(opacity),
                        Color(red: 1.0, green: 0.52, blue: 0.60).opacity(0.0)
                    ]),
                    center: CGPoint(x: chX, y: cheekY),
                    startRadius: 1,
                    endRadius: cheekR
                )
            )
        }
    }

    private func drawGlossyEyes(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let eyeY: CGFloat = species == .hippo ? cy - r * 0.26 : cy - r * 0.12
        let eyeOffsetX: CGFloat = species == .hippo ? r * 0.38 : r * 0.39
        let eyeR: CGFloat = r * 0.175

        // Tiny expressive 3D eyebrows
        let browColor: Color = species == .panda
            ? Color(red: 0.22, green: 0.24, blue: 0.30).opacity(0.60)
            : Color(red: 0.34, green: 0.26, blue: 0.24).opacity(0.55)
        for side in [-1.0, 1.0] as [CGFloat] {
            let ex = cx + side * eyeOffsetX
            var brow = Path()
            brow.move(to: CGPoint(x: ex - eyeR * 0.65, y: eyeY - eyeR * 1.45))
            brow.addQuadCurve(
                to: CGPoint(x: ex + eyeR * 0.65, y: eyeY - eyeR * 1.45),
                control: CGPoint(x: ex, y: eyeY - eyeR * 1.85)
            )
            ctx.stroke(brow, with: .color(browColor), style: StrokeStyle(lineWidth: max(1.8, r * 0.065), lineCap: .round))
        }

        for side in [-1.0, 1.0] as [CGFloat] {
            let ex = cx + side * eyeOffsetX
            if isBlinking || mood == .tickled {
                var arc = Path()
                arc.move(to: CGPoint(x: ex - eyeR * 0.85, y: eyeY + eyeR * 0.12))
                arc.addQuadCurve(
                    to: CGPoint(x: ex + eyeR * 0.85, y: eyeY + eyeR * 0.12),
                    control: CGPoint(x: ex, y: eyeY - eyeR * 1.15)
                )
                let strokeCol: Color = species == .panda ? .white : Color(red: 0.18, green: 0.16, blue: 0.20)
                ctx.stroke(arc, with: .color(strokeCol), style: StrokeStyle(lineWidth: max(2.4, r * 0.085), lineCap: .round))
            } else if mood == .ouch {
                var squint = Path()
                if side < 0 {
                    squint.move(to: CGPoint(x: ex - eyeR * 0.78, y: eyeY - eyeR * 0.56))
                    squint.addLine(to: CGPoint(x: ex + eyeR * 0.60, y: eyeY))
                    squint.addLine(to: CGPoint(x: ex - eyeR * 0.78, y: eyeY + eyeR * 0.56))
                } else {
                    squint.move(to: CGPoint(x: ex + eyeR * 0.78, y: eyeY - eyeR * 0.56))
                    squint.addLine(to: CGPoint(x: ex - eyeR * 0.60, y: eyeY))
                    squint.addLine(to: CGPoint(x: ex + eyeR * 0.78, y: eyeY + eyeR * 0.56))
                }
                let strokeCol: Color = species == .panda ? .white : Color(red: 0.18, green: 0.16, blue: 0.20)
                ctx.stroke(squint, with: .color(strokeCol), style: StrokeStyle(lineWidth: max(2.4, r * 0.085), lineCap: .round, lineJoin: .round))
            } else {
                // Soft white sclera rim (makes Pixar eyes pop!)
                let scleraR = eyeR * 1.06
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ex - scleraR, y: eyeY - scleraR, width: scleraR * 2, height: scleraR * 2)),
                    with: .color(Color.white.opacity(species == .panda ? 0.96 : 0.90))
                )

                // Deep glossy espresso-obsidian iris sphere
                let irisR = eyeR * 0.86
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ex - irisR, y: eyeY - irisR, width: irisR * 2, height: irisR * 2)),
                    with: .radialGradient(
                        Gradient(colors: [
                            Color(red: 0.32, green: 0.24, blue: 0.22),
                            Color(red: 0.13, green: 0.11, blue: 0.14),
                            Color(red: 0.06, green: 0.06, blue: 0.09)
                        ]),
                        center: CGPoint(x: ex + irisR * 0.18, y: eyeY + irisR * 0.26),
                        startRadius: 1,
                        endRadius: irisR * 1.05
                    )
                )

                // Crisp primary upper-left studio catchlight
                let hi1 = eyeR * 0.50
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ex - eyeR * 0.44, y: eyeY - eyeR * 0.52, width: hi1, height: hi1)),
                    with: .color(.white)
                )

                // Secondary smaller lower-right bounce catchlight
                let hi2 = eyeR * 0.24
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ex + eyeR * 0.20, y: eyeY + eyeR * 0.22, width: hi2, height: hi2)),
                    with: .color(.white.opacity(0.82))
                )
            }
        }
    }

    private func drawClayNoseAndMouth(ctx: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let strokeColor = Color(red: 0.28, green: 0.22, blue: 0.24)

        // Nose (Hippo already has sculpted wide nostrils on its snout!)
        if species != .hippo {
            let noseY: CGFloat = species == .fox ? cy + r * 0.24 : cy + r * 0.15
            let noseW: CGFloat = species == .cat ? r * 0.24 : r * 0.30
            let noseH: CGFloat = species == .cat ? r * 0.17 : r * 0.21
            let noseRect = CGRect(x: cx - noseW * 0.5, y: noseY - noseH * 0.5, width: noseW, height: noseH)

            let noseTopColor: Color
            let noseBottomColor: Color
            switch species {
            case .cat:
                noseTopColor = Color(red: 1.0, green: 0.64, blue: 0.72)
                noseBottomColor = Color(red: 0.88, green: 0.42, blue: 0.54)
            default:
                noseTopColor = Color(red: 0.36, green: 0.28, blue: 0.28)
                noseBottomColor = Color(red: 0.14, green: 0.11, blue: 0.13)
            }

            ctx.fill(
                Path(ellipseIn: noseRect),
                with: .radialGradient(
                    Gradient(colors: [noseTopColor, noseBottomColor]),
                    center: CGPoint(x: cx - noseW * 0.15, y: noseY - noseH * 0.20),
                    startRadius: 1,
                    endRadius: noseW * 0.68
                )
            )
            // Nose specular dot
            ctx.fill(
                Path(ellipseIn: CGRect(x: cx - noseW * 0.22, y: noseY - noseH * 0.30, width: noseW * 0.28, height: noseH * 0.24)),
                with: .color(.white.opacity(0.65))
            )
        }

        // Expressive Mouth
        let mouthY: CGFloat = species == .hippo ? cy + r * 0.60 : (species == .fox ? cy + r * 0.48 : cy + r * 0.40)

        switch mood {
        case .calmOpen:
            let mRect = CGRect(x: cx - r * 0.26, y: mouthY - r * 0.10, width: r * 0.52, height: r * 0.30)
            ctx.fill(Path(ellipseIn: mRect), with: .color(Color(red: 0.76, green: 0.26, blue: 0.36)))
            let tongue = CGRect(x: cx - r * 0.16, y: mouthY + r * 0.04, width: r * 0.32, height: r * 0.14)
            ctx.fill(Path(ellipseIn: tongue), with: .color(Color(red: 0.98, green: 0.58, blue: 0.66)))

        case .ouch:
            var wave = Path()
            wave.move(to: CGPoint(x: cx - r * 0.20, y: mouthY + r * 0.06))
            wave.addQuadCurve(to: CGPoint(x: cx + r * 0.20, y: mouthY + r * 0.06), control: CGPoint(x: cx, y: mouthY - r * 0.14))
            ctx.stroke(wave, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.2, r * 0.072), lineCap: .round))

        case .sparkling, .tickled, .curious:
            if species == .cat {
                // Classic cute 'w' kitty smile
                var kittySmile = Path()
                kittySmile.move(to: CGPoint(x: cx - r * 0.26, y: mouthY - r * 0.02))
                kittySmile.addQuadCurve(to: CGPoint(x: cx, y: mouthY - r * 0.02), control: CGPoint(x: cx - r * 0.13, y: mouthY + r * 0.20))
                kittySmile.addQuadCurve(to: CGPoint(x: cx + r * 0.26, y: mouthY - r * 0.02), control: CGPoint(x: cx + r * 0.13, y: mouthY + r * 0.20))
                ctx.stroke(kittySmile, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.2, r * 0.072), lineCap: .round, lineJoin: .round))
            } else if species == .hippo {
                // Cheerful wide hippo smile with two cute square hippo teeth!
                var smile = Path()
                smile.move(to: CGPoint(x: cx - r * 0.44, y: mouthY - r * 0.06))
                smile.addQuadCurve(to: CGPoint(x: cx + r * 0.44, y: mouthY - r * 0.06), control: CGPoint(x: cx, y: mouthY + r * 0.30))
                ctx.stroke(smile, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.4, r * 0.078), lineCap: .round))
                for side in [-1.0, 1.0] as [CGFloat] {
                    let tx = cx + side * r * 0.22 - r * 0.09
                    let toothRect = CGRect(x: tx, y: mouthY + r * 0.02, width: r * 0.18, height: r * 0.15)
                    ctx.fill(Path(roundedRect: toothRect, cornerRadius: r * 0.045), with: .color(.white))
                    ctx.stroke(Path(roundedRect: toothRect, cornerRadius: r * 0.045), with: .color(strokeColor.opacity(0.28)), lineWidth: 1)
                }
            } else {
                var smile = Path()
                smile.move(to: CGPoint(x: cx - r * 0.28, y: mouthY - r * 0.02))
                smile.addQuadCurve(to: CGPoint(x: cx + r * 0.28, y: mouthY - r * 0.02), control: CGPoint(x: cx, y: mouthY + r * 0.32))
                ctx.stroke(smile, with: .color(strokeColor), style: StrokeStyle(lineWidth: max(2.2, r * 0.075), lineCap: .round))
                if mood == .sparkling {
                    let teethRect = CGRect(x: cx - r * 0.15, y: mouthY + r * 0.02, width: r * 0.30, height: r * 0.10)
                    ctx.fill(Path(roundedRect: teethRect, cornerRadius: 3), with: .color(.white))
                }
            }
        }
    }
}
