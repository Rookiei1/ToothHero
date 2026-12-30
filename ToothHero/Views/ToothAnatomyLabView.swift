import SwiftUI

/// Interactive 2D vector longitudinal tooth cross-section lab.
/// Kids tap any tooth layer (enamel, dentin, pulp, gingiva, root/PDL) to inspect its scientific role.
struct ToothAnatomyLabView: View {
    @State private var selectedLayerID: String = "enamel"

    private var selectedLayer: ToothLayerSpec {
        ClinicCatalog.toothLayers.first(where: { $0.id == selectedLayerID }) ?? ClinicCatalog.toothLayers[0]
    }

    var body: some View {
        VStack(spacing: 16) {
            // Interactive Vector Tooth Cross-Section Diagram
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(red: 0.94, green: 0.98, blue: 1.0))

                Canvas { ctx, size in
                    drawCrossSection(ctx: &ctx, size: size)
                }
                .frame(height: 250)
                .contentShape(Rectangle())
                .gesture(
                    SpatialTapGesture()
                        .onEnded { value in
                            selectLayer(at: value.location)
                        }
                )

                // Floating direct hit labels for effortless tapping
                VStack {
                    HStack {
                        layerPin("enamel", xOffset: 0, yOffset: 16)
                    }
                    Spacer()
                }
            }
            .frame(height: 256)
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)

            // Layer selector pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ClinicCatalog.toothLayers) { layer in
                        let isActive = layer.id == selectedLayerID
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                selectedLayerID = layer.id
                            }
                            SoundEffectsEngine.shared.playBubble()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: layer.symbol)
                                    .font(.caption.bold())
                                Text(L10n.tr(layer.nameKey))
                                    .font(.subheadline.bold())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .foregroundStyle(isActive ? .white : Color(red: 0.18, green: 0.28, blue: 0.38))
                            .background(
                                isActive ? Color(red: 0.14, green: 0.62, blue: 0.84) : .white,
                                in: Capsule()
                            )
                            .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }

            // Detailed kid-friendly + scientifically accurate explanation card
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(selectedLayer.color)
                            .frame(width: 42, height: 42)
                            .overlay(Circle().stroke(Color.black.opacity(0.08), lineWidth: 1))
                        Image(systemName: selectedLayer.symbol)
                            .foregroundStyle(Color(red: 0.16, green: 0.26, blue: 0.38))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.tr(selectedLayer.nameKey))
                            .font(.headline.bold())
                        Text(L10n.tr(selectedLayer.medicalTermKey))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color(red: 0.14, green: 0.56, blue: 0.80))
                    }
                    Spacer()
                }

                Text(L10n.tr(selectedLayer.analogyKey))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(red: 0.86, green: 0.44, blue: 0.12))

                Text(L10n.tr(selectedLayer.detailKey))
                    .font(.footnote)
                    .foregroundStyle(Color(red: 0.22, green: 0.30, blue: 0.40))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
        }
    }

    private func layerPin(_ id: String, xOffset: CGFloat, yOffset: CGFloat) -> some View {
        EmptyView()
    }

    private func selectLayer(at pt: CGPoint) {
        // Approximate vertical/radial hit zones on the 250pt tall cross-section
        let y = pt.y
        if y < 65 {
            selectedLayerID = "enamel"
        } else if y < 110 {
            selectedLayerID = "dentin"
        } else if y < 152 {
            selectedLayerID = "pulp"
        } else if y < 185 {
            selectedLayerID = "gingiva"
        } else {
            selectedLayerID = "root_pdl"
        }
        SoundEffectsEngine.shared.playBubble()
    }

    private func drawCrossSection(ctx: inout GraphicsContext, size: CGSize) {
        let cx = size.width * 0.5

        // Alveolar bone / root socket backdrop
        let boneRect = CGRect(x: cx - 125, y: 148, width: 250, height: 96)
        ctx.fill(
            Path(roundedRect: boneRect, cornerRadius: 20),
            with: .color(Color(red: 0.94, green: 0.86, blue: 0.78).opacity(selectedLayerID == "root_pdl" ? 1.0 : 0.72))
        )

        // Pink Gingiva collar
        var gum = Path()
        gum.move(to: CGPoint(x: cx - 125, y: 152))
        gum.addQuadCurve(to: CGPoint(x: cx - 64, y: 122), control: CGPoint(x: cx - 96, y: 118))
        gum.addLine(to: CGPoint(x: cx + 64, y: 122))
        gum.addQuadCurve(to: CGPoint(x: cx + 125, y: 152), control: CGPoint(x: cx + 96, y: 118))
        gum.addLine(to: CGPoint(x: cx + 125, y: 170))
        gum.addLine(to: CGPoint(x: cx - 125, y: 170))
        gum.closeSubpath()
        ctx.fill(gum, with: .color(Color(red: 0.98, green: 0.62, blue: 0.71)))
        if selectedLayerID == "gingiva" {
            ctx.stroke(gum, with: .color(Color(red: 0.88, green: 0.22, blue: 0.44)), lineWidth: 3)
        }

        // Tooth Root & Cementum / PDL (two friendly molar roots)
        var roots = Path()
        roots.move(to: CGPoint(x: cx - 56, y: 122))
        roots.addQuadCurve(to: CGPoint(x: cx - 44, y: 228), control: CGPoint(x: cx - 66, y: 190))
        roots.addQuadCurve(to: CGPoint(x: cx - 14, y: 226), control: CGPoint(x: cx - 28, y: 238))
        roots.addQuadCurve(to: CGPoint(x: cx, y: 172), control: CGPoint(x: cx - 10, y: 185))
        roots.addQuadCurve(to: CGPoint(x: cx + 14, y: 226), control: CGPoint(x: cx + 10, y: 185))
        roots.addQuadCurve(to: CGPoint(x: cx + 44, y: 228), control: CGPoint(x: cx + 28, y: 238))
        roots.addQuadCurve(to: CGPoint(x: cx + 56, y: 122), control: CGPoint(x: cx + 66, y: 190))
        roots.closeSubpath()
        ctx.fill(roots, with: .color(Color(red: 0.92, green: 0.82, blue: 0.66)))
        ctx.stroke(
            roots,
            with: .color(selectedLayerID == "root_pdl" ? Color(red: 0.14, green: 0.56, blue: 0.86) : Color(red: 0.76, green: 0.64, blue: 0.48)),
            lineWidth: selectedLayerID == "root_pdl" ? 3.5 : 1.5
        )

        // Outer Enamel Crown (classic gentle molar M-shape)
        var enamel = Path()
        enamel.move(to: CGPoint(x: cx - 62, y: 128))
        enamel.addCurve(to: CGPoint(x: cx - 50, y: 34), control1: CGPoint(x: cx - 80, y: 84), control2: CGPoint(x: cx - 72, y: 42))
        enamel.addQuadCurve(to: CGPoint(x: cx, y: 44), control: CGPoint(x: cx - 24, y: 22))
        enamel.addQuadCurve(to: CGPoint(x: cx + 50, y: 34), control: CGPoint(x: cx + 24, y: 22))
        enamel.addCurve(to: CGPoint(x: cx + 62, y: 128), control1: CGPoint(x: cx + 72, y: 42), control2: CGPoint(x: cx + 80, y: 84))
        enamel.closeSubpath()
        ctx.fill(enamel, with: .color(Color(red: 0.96, green: 0.99, blue: 1.0)))
        ctx.stroke(
            enamel,
            with: .color(selectedLayerID == "enamel" ? Color(red: 0.14, green: 0.58, blue: 0.94) : Color(red: 0.70, green: 0.82, blue: 0.92)),
            lineWidth: selectedLayerID == "enamel" ? 4.0 : 2.0
        )

        // Inner Dentin Layer
        var dentin = Path()
        dentin.move(to: CGPoint(x: cx - 48, y: 128))
        dentin.addCurve(to: CGPoint(x: cx - 38, y: 54), control1: CGPoint(x: cx - 62, y: 92), control2: CGPoint(x: cx - 54, y: 58))
        dentin.addQuadCurve(to: CGPoint(x: cx, y: 64), control: CGPoint(x: cx - 18, y: 44))
        dentin.addQuadCurve(to: CGPoint(x: cx + 38, y: 54), control: CGPoint(x: cx + 18, y: 44))
        dentin.addCurve(to: CGPoint(x: cx + 48, y: 128), control1: CGPoint(x: cx + 54, y: 58), control2: CGPoint(x: cx + 62, y: 92))
        dentin.closeSubpath()
        ctx.fill(dentin, with: .color(Color(red: 0.99, green: 0.90, blue: 0.64)))
        if selectedLayerID == "dentin" {
            ctx.stroke(dentin, with: .color(Color(red: 0.92, green: 0.54, blue: 0.12)), lineWidth: 3.5)
        }

        // Inner Pulp Chamber + Root Canals (nerves & blood vessels)
        var pulp = Path()
        pulp.move(to: CGPoint(x: cx - 26, y: 128))
        pulp.addQuadCurve(to: CGPoint(x: cx - 22, y: 84), control: CGPoint(x: cx - 32, y: 100))
        pulp.addQuadCurve(to: CGPoint(x: cx, y: 92), control: CGPoint(x: cx - 10, y: 78))
        pulp.addQuadCurve(to: CGPoint(x: cx + 22, y: 84), control: CGPoint(x: cx + 10, y: 78))
        pulp.addQuadCurve(to: CGPoint(x: cx + 26, y: 128), control: CGPoint(x: cx + 32, y: 100))
        pulp.addLine(to: CGPoint(x: cx + 32, y: 214))
        pulp.addLine(to: CGPoint(x: cx + 22, y: 214))
        pulp.addLine(to: CGPoint(x: cx + 14, y: 142))
        pulp.addLine(to: CGPoint(x: cx - 14, y: 142))
        pulp.addLine(to: CGPoint(x: cx - 22, y: 214))
        pulp.addLine(to: CGPoint(x: cx - 32, y: 214))
        pulp.closeSubpath()
        ctx.fill(pulp, with: .color(Color(red: 0.95, green: 0.40, blue: 0.48)))
        if selectedLayerID == "pulp" {
            ctx.stroke(pulp, with: .color(Color(red: 0.80, green: 0.12, blue: 0.24)), lineWidth: 3.0)
        }
    }
}
