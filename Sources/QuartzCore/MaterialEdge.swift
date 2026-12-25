// SPDX-License-Identifier: Apache-2.0

// The soft shadow and thin rim of a shape on a bar's material: one simple look for every such
// shape (docs/spec/SwiftUI/NavigationStack.md, "The shadow and the rim").
import Foundation
import CoreGraphics

// Internal Swift ABI entry point for the bar shapes of UIKit and SwiftUI.
@_silgen_name("_NashiSetLayerMaterialEdge")
@usableFromInline
internal func nashiSetLayerMaterialEdge(_ layer: CALayer) {
    layer.nashiHasMaterialEdge = true
}

// Internal Swift ABI entry point defined in CoreGraphics/AlphaField.swift.
@_silgen_name("_NashiCompositeAlphaField")
private func nashiCompositeAlphaField(_ context: CGContext, _ field: [UInt8], _ columns: Int, _ rows: Int,
                                      _ rect: CGRect)

// A black Gaussian shadow of the shape, moved down, in points.
private let castOffset: CGFloat = 7
private let castDeviation: CGFloat = 16
private let castOpacity: CGFloat = 0.088
// Past this reach the shadow rounds to nothing.
private let castReach: CGFloat = 40
private let rimWidth: CGFloat = 2.0 / 3

extension CALayer {
    private var materialRadius: CGFloat {
        max(0, min(cornerRadius, bounds.width / 2, bounds.height / 2))
    }

    // Only the private shapes of a bar have the edge, and no bar is larger than a screen.
    private var drawsMaterialEdge: Bool {
        bounds.width > rimWidth && bounds.height > rimWidth && bounds.width.isFinite && bounds.height.isFinite
            && bounds.width <= 10_000 && bounds.height <= 1_000 && cornerRadius.isFinite
    }

    func renderMaterialShadow(in ctx: CGContext) {
        guard drawsMaterialEdge else { return }
        // The shadow is smooth: a sample every two points is stretched over the pixels.
        let step: CGFloat = 2
        let columns = Int(((bounds.width + 2 * castReach) / step).rounded(.up))
        let rows = Int(((bounds.height + 2 * castReach) / step).rounded(.up))
        let size = bounds.size, radius = materialRadius
        // The shape as horizontal slices a point high or less.
        let slices = Int(size.height.rounded(.up))
        let thickness = size.height / CGFloat(slices)
        let scale = castDeviation * CGFloat(2).squareRoot()
        // What each slice gives to each column, before its weight in a row.
        let across = (0..<(radius == 0 ? 1 : slices)).map { slice -> [CGFloat] in
            let y = (CGFloat(slice) + 0.5) * thickness
            let depth = max(0, radius - min(y, size.height - y))
            let inset = radius - (radius * radius - depth * depth).squareRoot()
            return (0..<columns).map { (column: Int) -> CGFloat in
                let x: CGFloat = -castReach + (CGFloat(column) + 0.5) * step
                let trailing: Double = erf(Double((size.width - inset - x) / scale))
                let leading: Double = erf(Double((inset - x) / scale))
                return CGFloat((trailing - leading) / 2)
            }
        }
        var field = [UInt8](repeating: 0, count: columns * rows)
        for row in 0..<rows {
            let y = -castReach + (CGFloat(row) + 0.5) * step
            let norm: CGFloat = thickness / (scale * CGFloat.pi.squareRoot())
            let weights: [CGFloat] = (0..<slices).map { (slice: Int) -> CGFloat in
                let center: CGFloat = (CGFloat(slice) + 0.5) * thickness
                let distance: CGFloat = (y - center) / scale
                return CGFloat(exp(Double(-distance * distance))) * norm
            }
            // A square-cornered shape, as large as a sheet, has every slice alike.
            let total = radius == 0 ? weights.reduce(0, +) : 0
            for column in 0..<columns {
                var coverage = total * across[0][column]
                if radius != 0 { for slice in 0..<slices { coverage += weights[slice] * across[slice][column] } }
                field[row * columns + column] = UInt8((coverage * castOpacity * 255).rounded())
            }
        }
        let left: CGFloat = bounds.minX - castReach
        let top: CGFloat = bounds.minY + castOffset - castReach
        let width: CGFloat = CGFloat(columns) * step, height: CGFloat = CGFloat(rows) * step
        nashiCompositeAlphaField(ctx, field, columns, rows, CGRect(x: left, y: top, width: width, height: height))
    }

    // A white line just inside the shape's edge, faint on a dark fill.
    func renderMaterialRim(in ctx: CGContext) {
        guard drawsMaterialEdge else { return }
        let line = bounds.insetBy(dx: rimWidth / 2, dy: rimWidth / 2)
        let radius = max(0, min(materialRadius - rimWidth / 2, line.width / 2, line.height / 2))
        ctx.saveGState()
        let darkFill = (backgroundColor?.components?.first ?? 1) < 0.5
        ctx.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: darkFill ? 0.11 : 1))
        ctx.setLineWidth(rimWidth)
        ctx.addPath(CGPath(roundedRect: line, cornerWidth: radius, cornerHeight: radius, transform: nil))
        ctx.strokePath()
        ctx.restoreGState()
    }
}
