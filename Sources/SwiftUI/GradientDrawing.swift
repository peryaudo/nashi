// SPDX-License-Identifier: Apache-2.0

// The pixels of a gradient, from docs/spec/SwiftUI/Gradients.md, "Drawing".
import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

/// A gradient with its colors as they look in one environment.
internal nonisolated struct ResolvedGradient: Equatable {
    /// Colors and locations as given, for another layer to draw.
    let paint: GradientPaint
    private let stops: [(color: [CGFloat], location: CGFloat)]

    init(_ paint: GradientPaint, environment: EnvironmentValues) {
        var resolved = paint
        var last = -CGFloat.infinity
        stops = paint.stops.indices.map { index in
            guard paint.stops[index].location.isFinite else { nashiUnimplemented("Gradient.Stop") }
            let look = environment.resolved(paint.stops[index].color.uiColor)
            resolved.stops[index].color = Color(look)
            var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
            guard look.getRed(&r, green: &g, blue: &b, alpha: &a), [r, g, b, a].allSatisfy(\.isFinite) else {
                nashiUnimplemented("Gradient.Stop.color")
            }
            // A location never goes back (SwiftUI/Gradients/irregular_stops_painting).
            last = max(last, paint.stops[index].location)
            return ([r, g, b, a], last)
        }
        self.paint = resolved
    }

    /// The stops' colors and locations follow from the resolved paint.
    static func == (lhs: ResolvedGradient, rhs: ResolvedGradient) -> Bool { lhs.paint == rhs.paint }

    /// The ramp as the stops of a Core Graphics gradient within 0...1, fine enough that
    /// its straight segments follow the perceptual mix.
    func ramp() -> (components: [CGFloat], locations: [CGFloat]) {
        var components: [CGFloat] = [], locations: [CGFloat] = []
        let breaks = ([0, 1] + stops.map(\.location).filter { $0 > 0 && $0 < 1 }).sorted()
        for (from, to) in zip(breaks, breaks.dropFirst()) where to > from {
            let middle = (from + to) / 2
            let next = stops.firstIndex { $0.location >= middle } ?? stops.count
            let low = stops[max(0, next - 1)], high = stops[min(next, stops.count - 1)]
            let span = high.location - low.location
            let count = max(1, Int(((to - from) * 256).rounded(.up)))
            for step in 0...count {
                let location = from + (to - from) * CGFloat(step) / CGFloat(count)
                components += perceptualMix(low.color, high.color, span > 0 ? (location - low.location) / span : 0)
                locations.append(location)
            }
        }
        return (components, locations)
    }

    /// `mask` covers `region`; the result has the gradient's colors where the mask has coverage.
    /// The unit points are mapped into `mapping`, in the coordinates of `region`.
    func image(mask: CGImage, region: CGRect, mapping: CGRect, scale: CGFloat) -> CGImage? {
        guard !stops.isEmpty else { return nil }
        let space = CGColorSpaceCreateDeviceRGB()
        let (components, locations) = ramp()
        guard let gradient = CGGradient(colorSpace: space, colorComponents: components, locations: locations, count: locations.count),
              let context = CGContext(data: nil, width: mask.width, height: mask.height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            nashiUnimplemented("Gradient")
        }
        context.draw(mask, in: CGRect(x: 0, y: 0, width: mask.width, height: mask.height))
        context.translateBy(x: 0, y: CGFloat(mask.height))
        context.scaleBy(x: scale, y: -scale)
        context.translateBy(x: -region.minX, y: -region.minY)
        context.setBlendMode(.sourceIn)
        func point(_ unit: UnitPoint) -> CGPoint {
            let p = CGPoint(x: mapping.minX + unit.x * mapping.width, y: mapping.minY + unit.y * mapping.height)
            guard p.x.isFinite, p.y.isFinite else { nashiUnimplemented("UnitPoint") }
            return p
        }
        // The ramp's color at 1 (SwiftUI/Gradients/degenerate_linear_axis).
        func solid() {
            let c = Array(components.suffix(4))
            context.setFillColor(CGColor(colorSpace: space, components: c)!)
            context.fill(region)
        }
        let options: CGGradientDrawingOptions = [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        switch paint.geometry {
        case let .linear(start, end):
            let a = point(start), b = point(end)
            // Without an axis the whole area has one color.
            if a == b { solid() } else { context.drawLinearGradient(gradient, start: a, end: b, options: options) }
        case let .radial(center, start, end):
            guard start.isFinite, end.isFinite, start >= 0, end >= 0 else { nashiUnimplemented("RadialGradient") }
            let middle = point(center)
            // Likewise between equal radii (degenerate_radial_radii).
            if start == end { solid() } else {
                context.drawRadialGradient(gradient, startCenter: middle, startRadius: start,
                                           endCenter: middle, endRadius: end, options: options)
            }
        }
        return context.makeImage()
    }

    func image(over text: UIImage, visible: CGRect, mapping: CGRect) -> UIImage? {
        guard let mask = text.cgImage else { nashiUnimplemented("Gradient") }
        let scale = text.scale
        let region = CGRect(origin: visible.origin, size: CGSize(width: CGFloat(mask.width) / scale, height: CGFloat(mask.height) / scale))
        return image(mask: mask, region: region, mapping: mapping, scale: scale).map { UIImage(cgImage: $0, scale: scale, orientation: .up) }
    }
}

extension ShapePaint {
    /// Whether there is a color or a gradient to draw.
    var isResolved: Bool { color != nil || gradient != nil }

    /// The pixels of `path`, which `region` covers, in the color or the gradient. `kept` holds the
    /// picture drawn last, which is not worked out anew.
    func image(of path: Path, region: CGRect, scale: CGFloat, kept: inout ShapeRaster?) -> CGImage? {
        let key = ShapeRaster.Key(elements: path.elements, operation: operation, color: color?.cgColor,
                                  gradient: gradient, mapping: mapping, region: region, scale: scale)
        if let kept, kept.key == key { return kept.image }
        let cost = NashiCostParts.begin(.paintShapes)
        defer { NashiCostParts.end(cost) }
        nashiPaintCounts.add(.shapes)
        // A gradient takes the coverage of a mask of any opaque color.
        guard let mask = path.image(operation, color: (color ?? .white).cgColor, region: region, scale: scale) else { return nil }
        let image = if let gradient { gradient.image(mask: mask, region: region, mapping: mapping, scale: scale) } else { mask }
        kept = image.map { ShapeRaster(key: key, image: $0) }
        return image
    }
}

/// Oklab (Björn Ottosson, "A perceptual color space for image processing") of premultiplied
/// sRGB colors, mixed at `t`, which the gradient's perceptual space matches on a stroked shape
/// (SwiftUI/Gradients/stroke_mapping_rect).
private nonisolated func perceptualMix(_ first: [CGFloat], _ second: [CGFloat], _ t: CGFloat) -> [CGFloat] {
    let t = min(1, max(0, t))
    let alpha = first[3] + (second[3] - first[3]) * t
    let weight = alpha > 0 ? second[3] * t / alpha : (first[3] > 0 ? 0 : second[3] > 0 ? 1 : t)
    func decode(_ v: CGFloat) -> CGFloat {
        abs(v) <= 0.04045 ? v / 12.92 : copysign(pow((abs(v) + 0.055) / 1.055, 2.4), v)
    }
    func encode(_ v: CGFloat) -> CGFloat {
        abs(v) <= 0.0031308 ? v * 12.92 : copysign(1.055 * pow(abs(v), 1 / 2.4) - 0.055, v)
    }
    func lab(_ c: [CGFloat]) -> [CGFloat] {
        let r = decode(c[0]), g = decode(c[1]), b = decode(c[2])
        return [cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b),
                cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b),
                cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)]
    }
    // The second matrix of Oklab is linear, so mixing the cube roots is the same mix.
    let mixed = zip(lab(first), lab(second)).map { a, b -> CGFloat in
        let v = a + (b - a) * weight
        return v * v * v
    }
    let (l, m, s) = (mixed[0], mixed[1], mixed[2])
    let linear = [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                  -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                  -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s]
    return linear.map { min(1, max(0, encode($0))) } + [min(1, max(0, alpha))]
}
