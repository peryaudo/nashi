// SPDX-License-Identifier: Apache-2.0

// The pixels of a canvas: docs/spec/SwiftUI/Canvas.md, "Drawing".
import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

/// The renderer runs on the main thread; its context's members are not isolated.
internal func onMain<T>(_ body: @MainActor () -> T) -> T {
    nonisolated(unsafe) var result: T?
    MainActor.assumeIsolated { result = body() }
    return result!
}

extension CGAffineTransform {
    internal var isFinite: Bool { [a, b, c, d, tx, ty].allSatisfy(\.isFinite) }
    internal var isInvertible: Bool { isFinite && a * d - b * c != 0 }
}

extension CGRect {
    /// The rectangle of `size` whose unit point `anchor` lies at `point`.
    internal init(anchoring anchor: UnitPoint, of size: CGSize, at point: CGPoint) {
        self.init(x: point.x - anchor.x * size.width, y: point.y - anchor.y * size.height, width: size.width, height: size.height)
    }
}

/// A rectangle of device pixels, y down from the canvas' top-left corner.
internal struct PixelRect {
    var x, y, width, height: Int
    var isEmpty: Bool { width <= 0 || height <= 0 }
    var count: Int { isEmpty ? 0 : width * height }

    func intersection(_ other: PixelRect) -> PixelRect {
        let left = max(x, other.x), top = max(y, other.y)
        return PixelRect(x: left, y: top, width: max(0, min(x + width, other.x + other.width) - left),
                         height: max(0, min(y + height, other.y + other.height) - top))
    }
    func expanded(by margin: Int) -> PixelRect {
        PixelRect(x: x - margin, y: y - margin, width: width + 2 * margin, height: height + 2 * margin)
    }
}

/// Premultiplied RGBA pixels of a rectangle.
internal struct Pixels {
    var rect: PixelRect
    var data: [UInt8]

    init(_ rect: PixelRect) {
        self.rect = rect
        data = [UInt8](repeating: 0, count: rect.count * 4)
    }
}

/// A new premultiplied RGBA bitmap; nil when the rectangle is empty.
private func bitmap(_ width: Int, _ height: Int) -> CGContext? {
    guard width > 0, height > 0 else { return nil }
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        nashiUnimplemented("GraphicsContext")
    }
    return context
}

private func read(_ context: CGContext, _ rect: PixelRect) -> Pixels {
    var result = Pixels(rect)
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self), stride = context.bytesPerRow
    for row in 0..<rect.height {
        for column in 0..<rect.width * 4 { result.data[row * rect.width * 4 + column] = bytes[row * stride + column] }
    }
    return result
}

private func write(_ pixels: Pixels, to context: CGContext) {
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self), stride = context.bytesPerRow
    let width = pixels.rect.width * 4
    for row in 0..<pixels.rect.height {
        for column in 0..<width { bytes[row * stride + column] = pixels.data[row * width + column] }
    }
}

/// The layer that contexts draw into; copies of a context share it.
@usableFromInline internal final class CanvasSurface {
    let size: CGSize
    let scale: CGFloat
    let width, height: Int
    private let context: CGContext?
    /// The bounds, in the canvas' coordinates, of the geometry drawn into the layer.
    private(set) var drawn = CGRect.null
    private(set) var drawnThroughFilter = false

    func note(_ bounds: CGRect, filtered: Bool) {
        drawn = drawn.union(bounds)
        if filtered && !bounds.isNull { drawnThroughFilter = true }
    }

    init(size: CGSize, scale: CGFloat) {
        let columns = (size.width * scale).rounded(), rows = (size.height * scale).rounded()
        // A bound on the memory of one layer, not an oracle limit.
        guard columns >= 0, rows >= 0, columns * rows <= CGFloat(1 << 25) else { nashiUnimplemented("Canvas size") }
        (self.size, self.scale, width, height) = (size, scale, Int(columns), Int(rows))
        context = bitmap(width, height)
    }

    var bounds: CGRect { CGRect(origin: .zero, size: size) }
    var pixelBounds: PixelRect { PixelRect(x: 0, y: 0, width: width, height: height) }

    /// From user space to device pixels.
    func device(_ transform: CGAffineTransform) -> CGAffineTransform {
        guard transform.isFinite else { nashiUnimplemented("GraphicsContext.transform") }
        return transform.concatenating(CGAffineTransform(scaleX: scale, y: scale))
    }

    func image() -> UIImage? {
        context?.makeImage().map { UIImage(cgImage: $0, scale: scale, orientation: .up) }
    }

    func pixels() -> Pixels {
        guard let context else { return Pixels(pixelBounds) }
        return read(context, pixelBounds)
    }

    /// A bitmap of `region` that draws in user space.
    func drawingContext(_ device: CGAffineTransform, region: PixelRect) -> CGContext? {
        guard let context = bitmap(region.width, region.height) else { return nil }
        context.concatenate(device
            .concatenating(CGAffineTransform(translationX: -CGFloat(region.x), y: -CGFloat(region.y)))
            .concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: CGFloat(region.height))))
        return context
    }

    /// How much of each pixel of `region` the filled or stroked path covers.
    func coverage(of path: Path, _ operation: ShapeOperation, device: CGAffineTransform, region: PixelRect) -> [UInt8] {
        let none = [UInt8](repeating: 0, count: region.count)
        // A transform without an inverse leaves no area.
        guard path.paintedEdges(operation) != nil, device.isInvertible,
              let context = drawingContext(device, region: region) else { return none }
        for element in path.elements {
            switch element {
            case .move(let p): context.move(to: p)
            case .line(let p): context.addLine(to: p)
            case .quadCurve(let p, let c): context.addQuadCurve(to: p, control: c)
            case .curve(let p, let a, let b): context.addCurve(to: p, control1: a, control2: b)
            case .closeSubpath: context.closePath()
            }
        }
        let white = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [1, 1, 1, 1])!
        switch operation {
        case .fill(let style):
            context.setShouldAntialias(style.isAntialiased)
            context.setFillColor(white)
            context.fillPath(using: style.isEOFilled ? .evenOdd : .winding)
        case .stroke(let style):
            context.setStrokeColor(white)
            context.setLineWidth(style.lineWidth)
            context.setLineCap(style.lineCap)
            context.setLineJoin(style.lineJoin)
            context.setMiterLimit(style.miterLimit)
            context.setLineDash(phase: style.dashPhase, lengths: style.dash)
            context.strokePath()
        }
        return alpha(read(context, region))
    }

    /// The pixels that may hold something of a user-space rectangle.
    func pixelRect(of rect: CGRect, device: CGAffineTransform) -> PixelRect {
        let empty = PixelRect(x: 0, y: 0, width: 0, height: 0)
        guard !rect.isNull, device.isFinite else { return empty }
        let found = rect.applying(device)
        // Far outside any layer the edges only have to stay outside.
        let limit = CGFloat(1 << 20)
        func clamped(_ value: CGFloat) -> Int {
            guard !value.isNaN else { nashiUnimplemented("GraphicsContext with a coordinate that is not a number") }
            return Int(min(limit, max(-limit, value)))
        }
        let left = clamped(found.minX.rounded(.down) - 1), top = clamped(found.minY.rounded(.down) - 1)
        return PixelRect(x: left, y: top, width: clamped(found.maxX.rounded(.up) + 1) - left,
                         height: clamped(found.maxY.rounded(.up) + 1) - top)
    }

    /// Composites `source` with the mode and alpha, where `coverage`, of the source's rectangle, says how far.
    func composite(_ source: Pixels, coverage: [UInt8]?, mode: CGBlendMode, alpha: Double) {
        let area = source.rect.intersection(pixelBounds)
        guard let context, !area.isEmpty, let layer = bitmap(area.width, area.height) else { return }
        var clipped = Pixels(area)
        var mask = coverage.map { _ in [UInt8](repeating: 0, count: area.count) }
        for row in 0..<area.height {
            let from = (row + area.y - source.rect.y) * source.rect.width + area.x - source.rect.x
            clipped.data.replaceSubrange(row * area.width * 4..<(row + 1) * area.width * 4,
                                         with: source.data[from * 4..<(from + area.width) * 4])
            if let coverage { mask!.replaceSubrange(row * area.width..<(row + 1) * area.width, with: coverage[from..<from + area.width]) }
        }
        write(clipped, to: layer)
        guard let image = layer.makeImage() else { nashiUnimplemented("GraphicsContext") }
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self), stride = context.bytesPerRow
        var before: [UInt8] = []
        if mask != nil {
            before.reserveCapacity(area.count * 4)
            for row in area.y..<area.y + area.height {
                let start = row * stride + area.x * 4
                before.append(contentsOf: UnsafeBufferPointer(start: bytes + start, count: area.width * 4))
            }
        }
        context.saveGState()
        context.setBlendMode(mode)
        context.setAlpha(CGFloat(alpha))
        context.draw(image, in: CGRect(x: area.x, y: height - area.y - area.height, width: area.width, height: area.height))
        context.restoreGState()
        guard let mask else { return }
        for row in 0..<area.height {
            for column in 0..<area.width {
                let weight = Int(mask[row * area.width + column])
                if weight == 255 { continue }
                for channel in 0..<4 {
                    let index = (row + area.y) * stride + (column + area.x) * 4 + channel
                    let old = Int(before[(row * area.width + column) * 4 + channel])
                    bytes[index] = UInt8((old * (255 - weight) + Int(bytes[index]) * weight + 127) / 255)
                }
            }
        }
    }
}

private func alpha(_ pixels: Pixels) -> [UInt8] {
    (0..<pixels.rect.count).map { pixels.data[$0 * 4 + 3] }
}

private func product(_ a: UInt8, _ b: UInt8) -> UInt8 { UInt8((Int(a) * Int(b) + 127) / 255) }

/// A filter and the transform it was added under.
internal struct CanvasFilter {
    let filter: GraphicsContext.Filter
    let transform: CGAffineTransform
}

/// One of the layers a filtered drawing is made of, and how it lies on those below.
private struct FilteredLayer {
    let pixels: Pixels
    let mode: GraphicsContext.BlendMode
}

/// What a copy of a context has of its own.
@usableFromInline internal struct CanvasState {
    var environment: EnvironmentValues
    var opacity = 1.0
    var blendMode = GraphicsContext.BlendMode.normal
    var transform = CGAffineTransform.identity
    var filters: [CanvasFilter] = []
    /// Nil where nothing is clipped; else one value for each pixel of the layer.
    var mask: [UInt8]?
    /// The bounds of the clips, in the canvas' coordinates.
    var clipBounds: CGRect
    var clipBoundsKnown = true

    init(environment: EnvironmentValues, bounds: CGRect) {
        self.environment = environment
        clipBounds = bounds
    }

    mutating func clip(with other: [UInt8]) {
        mask = mask.map { zip($0, other).map(product) } ?? other
    }

    static func unit(_ value: Double, _ api: String) -> Double {
        guard !value.isNaN else { nashiUnimplemented(api) }
        return min(1, max(0, value))
    }
}

extension GraphicsContext.ClipOptions {
    /// Whether the clip is inverted; traps on an option without a name.
    internal func isInverse(_ api: String) -> Bool {
        guard rawValue & ~1 == 0 else { nashiUnimplemented(api) }
        return contains(.inverse)
    }
}

/// A color in unit sRGB components, not premultiplied.
private typealias RGBA = SIMD4<Double>

private enum CanvasPaint {
    case solid(RGBA)
    /// The color at a point of user space.
    case varying((CGPoint) -> RGBA)
}

private func components(_ color: Color, _ environment: EnvironmentValues) -> RGBA {
    let look = environment.resolved(color.uiColor)
    var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
    guard look.getRed(&r, green: &g, blue: &b, alpha: &a), [r, g, b, a].allSatisfy(\.isFinite) else {
        nashiUnimplemented("GraphicsContext.Shading.color")
    }
    return RGBA(Double(r), Double(g), Double(b), Double(a)).clamped(lowerBound: .zero, upperBound: .one)
}

/// The color at `t` of stops given in order, ends held beyond them.
private func sample(_ stops: [(location: Double, color: RGBA)], at t: Double) -> RGBA {
    guard let first = stops.first, let last = stops.last else { return .zero }
    if !(t > first.location) { return first.color }
    if t >= last.location { return last.color }
    var low = 0, high = stops.count - 1
    while high - low > 1 {
        let middle = (low + high) / 2
        if stops[middle].location <= t { low = middle } else { high = middle }
    }
    let a = stops[low], b = stops[high]
    let fraction = b.location > a.location ? (t - a.location) / (b.location - a.location) : 1
    func premultiplied(_ c: RGBA) -> RGBA { RGBA(c.x * c.w, c.y * c.w, c.z * c.w, c.w) }
    let mixed = premultiplied(a.color) + (premultiplied(b.color) - premultiplied(a.color)) * fraction
    return mixed.w > 0 ? RGBA(mixed.x / mixed.w, mixed.y / mixed.w, mixed.z / mixed.w, mixed.w) : .zero
}

private func decoded(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
private func encoded(_ v: Double) -> Double { v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055 }

/// A shading gradient: interpolated between its stops in sRGB, or in linear light.
private func gradientColors(_ gradient: Gradient, _ options: GraphicsContext.GradientOptions,
                            _ environment: EnvironmentValues) -> (Double) -> RGBA {
    guard options.rawValue & ~7 == 0 else { nashiUnimplemented("GraphicsContext.GradientOptions") }
    let linear = options.contains(.linearColor)
    var last = -Double.infinity
    let stops = gradient.stops.map { stop -> (location: Double, color: RGBA) in
        guard stop.location.isFinite else { nashiUnimplemented("Gradient.Stop") }
        last = max(last, Double(stop.location))
        var color = components(stop.color, environment)
        if linear { color = RGBA(decoded(color.x), decoded(color.y), decoded(color.z), color.w) }
        return (last, color)
    }
    return { t in
        var t = t
        if options.contains(.mirror) {
            let turn = t - 2 * (t / 2).rounded(.down)
            t = turn > 1 ? 2 - turn : turn
        } else if options.contains(.repeat) {
            t -= t.rounded(.down)
        }
        let color = sample(stops, at: t)
        return linear ? RGBA(encoded(color.x), encoded(color.y), encoded(color.z), color.w) : color
    }
}

extension GraphicsContext {
    /// The shading's colors for an object of `bounds`, in user space.
    @MainActor private func paint(_ shading: Shading, bounds: CGRect) -> CanvasPaint {
        let environment = state.environment
        switch shading.source {
        case let .color(color):
            return .solid(components(color, environment))
        case let .linear(gradient, start, end, options):
            guard [start.x, start.y, end.x, end.y].allSatisfy(\.isFinite) else {
                nashiUnimplemented("GraphicsContext.Shading.linearGradient(_:startPoint:endPoint:options:)")
            }
            let colors = gradientColors(gradient, options, environment)
            let dx = end.x - start.x, dy = end.y - start.y, length = dx * dx + dy * dy
            return .varying { colors(length > 0 ? Double(((($0.x - start.x) * dx + ($0.y - start.y) * dy) / length)) : 1) }
        case let .radial(gradient, center, start, end, options):
            guard [center.x, center.y, start, end].allSatisfy(\.isFinite), start >= 0, end >= 0 else {
                nashiUnimplemented("GraphicsContext.Shading.radialGradient(_:center:startRadius:endRadius:options:)")
            }
            let colors = gradientColors(gradient, options, environment)
            return .varying { colors(start == end ? 1 : Double((hypot($0.x - center.x, $0.y - center.y) - start) / (end - start))) }
        case let .conic(gradient, center, angle, options):
            guard center.x.isFinite, center.y.isFinite, angle.radians.isFinite else {
                nashiUnimplemented("GraphicsContext.Shading.conicGradient(_:center:angle:options:)")
            }
            let colors = gradientColors(gradient, options, environment)
            return .varying {
                let turns = (Double(atan2($0.y - center.y, $0.x - center.x)) - angle.radians) / (2 * .pi)
                return colors(turns - turns.rounded(.down))
            }
        case let .style(style):
            return paint(style, bounds: bounds)
        case .foreground:
            return paint(foregroundPaint(environment), bounds: bounds)
        }
    }

    @MainActor private func paint(_ style: any ShapeStyle, bounds: CGRect) -> CanvasPaint {
        let api = "GraphicsContext.Shading.style(_:)"
        let environment = state.environment
        let base = (style as? AnyShapeStyle)?.base ?? style
        if let color = Color(style: base) { return .solid(components(color, environment)) }
        if case let .gradient(gradient) = ForegroundPaint.gradient(of: base) {
            return paint(ShapePaint(operation: .fill(FillStyle()), color: nil,
                                    gradient: ResolvedGradient(gradient, environment: environment)), bounds: bounds)
        }
        if base is TintShapeStyle {
            return .solid(components(Color(environment.foregroundColor(own: .tint)), environment))
        }
        guard let hierarchical = base as? HierarchicalShapeStyle else { nashiUnimplemented(api) }
        // The second level of a color is that color at half its opacity (SwiftUI/Canvas/style_shading_hierarchical).
        if hierarchical.level == 1, case .color(let outer)? = environment.foregroundPaint {
            return .solid(components(outer.opacity(0.5), environment))
        }
        let level = ForegroundPaint.level(hierarchical.level)
        if let gradient = environment.foregroundGradient(own: level) {
            return paint(ShapePaint(operation: .fill(FillStyle()), color: nil, gradient: gradient), bounds: bounds)
        }
        return .solid(components(Color(environment.foregroundColor(own: level)), environment))
    }

    /// A color, or a gradient whose unit points are those of the object's bounds, as on a shape.
    @MainActor private func paint(_ shape: ShapePaint, bounds: CGRect) -> CanvasPaint {
        if let color = shape.color { return .solid(components(Color(color), state.environment)) }
        guard let gradient = shape.gradient, !bounds.isNull else { nashiUnimplemented("GraphicsContext.Shading.style(_:)") }
        let (values, locations) = gradient.ramp()
        let stops = locations.indices.map { index in
            (location: Double(locations[index]),
             color: RGBA(Double(values[index * 4]), Double(values[index * 4 + 1]), Double(values[index * 4 + 2]), Double(values[index * 4 + 3])))
        }
        func point(_ unit: UnitPoint) -> CGPoint {
            CGPoint(x: bounds.minX + unit.x * bounds.width, y: bounds.minY + unit.y * bounds.height)
        }
        switch gradient.paint.geometry {
        case let .linear(start, end):
            let a = point(start), b = point(end)
            let dx = b.x - a.x, dy = b.y - a.y, length = dx * dx + dy * dy
            return .varying { sample(stops, at: length > 0 ? Double((($0.x - a.x) * dx + ($0.y - a.y) * dy) / length) : 1) }
        case let .radial(center, start, end):
            guard start.isFinite, end.isFinite, start >= 0, end >= 0 else { nashiUnimplemented("RadialGradient") }
            let middle = point(center)
            return .varying { sample(stops, at: start == end ? 1 : Double((hypot($0.x - middle.x, $0.y - middle.y) - start) / (end - start))) }
        }
    }

    /// The paint's premultiplied colors over a region, and its alpha where it is one color.
    private func colors(_ paint: CanvasPaint, device: CGAffineTransform, region: PixelRect) -> (Pixels, Double) {
        var result = Pixels(region)
        func bytes(_ color: RGBA) -> (UInt8, UInt8, UInt8, UInt8) {
            let c = color.clamped(lowerBound: .zero, upperBound: .one)
            return (UInt8((c.x * c.w * 255).rounded()), UInt8((c.y * c.w * 255).rounded()),
                    UInt8((c.z * c.w * 255).rounded()), UInt8((c.w * 255).rounded()))
        }
        func set(_ index: Int, _ value: (UInt8, UInt8, UInt8, UInt8)) {
            (result.data[index * 4], result.data[index * 4 + 1], result.data[index * 4 + 2], result.data[index * 4 + 3]) = value
        }
        switch paint {
        case .solid(let color):
            let value = bytes(color)
            for index in 0..<region.count { set(index, value) }
            return (result, color.w)
        case .varying(let color):
            let inverse = device.inverted()
            for row in 0..<region.height {
                for column in 0..<region.width {
                    let pixel = CGPoint(x: CGFloat(region.x + column) + 0.5, y: CGFloat(region.y + row) + 0.5)
                    set(row * region.width + column, bytes(color(pixel.applying(inverse))))
                }
            }
            return (result, 1)
        }
    }

    /// Tells the surface what an operation on a user-space rectangle draws within the clips.
    private func note(_ bounds: CGRect) {
        surface.note(bounds.applying(state.transform).intersection(state.clipBounds), filtered: !state.filters.isEmpty)
    }

    /// The pixels an operation on `bounds` has to make: with filters, all that can reach the layer.
    private func region(of bounds: CGRect) -> PixelRect {
        let device = surface.device(state.transform)
        var found = surface.pixelRect(of: bounds, device: device)
        guard !state.filters.isEmpty else { return found.intersection(surface.pixelBounds) }
        let reach = state.filters.reduce(0) { $0 + self.reach($1) }
        // An inverted shadow reaches wherever there is nothing.
        let everywhere = state.filters.contains {
            if case let .shadow(_, _, _, _, options) = $0.filter.kind { return options.contains(.invertsAlpha) }
            if case let .blur(_, opaque) = $0.filter.kind { return opaque }
            return false
        }
        if everywhere { return surface.pixelBounds.expanded(by: reach) }
        found = found.expanded(by: reach).intersection(surface.pixelBounds.expanded(by: reach))
        return found
    }

    /// The standard deviations in pixels, across and down, of a filter's `radius` under the transform
    /// the filter was added under.
    private func deviations(_ radius: CGFloat, _ filter: CanvasFilter) -> (x: Double, y: Double) {
        guard radius > 0 else { return (0, 0) }
        let t = filter.transform
        let x = radius * surface.scale * hypot(t.a, t.c), y = radius * surface.scale * hypot(t.b, t.d)
        // A shear, or unequal scales that are then turned, would blur along other axes than these.
        guard t.isFinite, abs(t.a * t.b + t.c * t.d) <= 1e-9 * hypot(t.a, t.c) * hypot(t.b, t.d), x <= 1024, y <= 1024 else {
            nashiUnimplemented("GraphicsContext.addFilter(_:options:)")
        }
        return (Double(x), Double(y))
    }

    /// A shadow's offset in pixels, by the transform the shadow was added under.
    private func shadowOffset(_ offset: CGSize, _ filter: CanvasFilter) -> (x: Int, y: Int) {
        guard offset != .zero else { return (0, 0) }
        let t = filter.transform
        let x = ((offset.width * t.a + offset.height * t.c) * surface.scale).rounded()
        let y = ((offset.width * t.b + offset.height * t.d) * surface.scale).rounded()
        guard abs(x) <= 4096, abs(y) <= 4096 else { nashiUnimplemented("GraphicsContext.addFilter(_:options:)") }
        return (Int(x), Int(y))
    }

    private func reach(_ filter: CanvasFilter) -> Int {
        func spread(_ radius: CGFloat) -> Int {
            let sigma = deviations(radius, filter)
            return Int((3 * max(sigma.x, sigma.y)).rounded(.up))
        }
        switch filter.filter.kind {
        case let .blur(radius, _):
            return spread(radius)
        case let .shadow(_, radius, offset, _, _):
            let moved = shadowOffset(offset, filter)
            return spread(radius) + max(abs(moved.x), abs(moved.y))
        }
    }

    /// The layers that filtered layers of one object become, bottom first. A blur takes each by itself,
    /// a shadow takes them as one object.
    private func apply(_ filter: CanvasFilter, to layers: [FilteredLayer], paintAlpha: Double) -> [FilteredLayer] {
        switch filter.filter.kind {
        case let .blur(radius, opaque):
            return layers.map { FilteredLayer(pixels: blur($0.pixels, radius, opaque, filter), mode: $0.mode) }
        case let .shadow(color, radius, offset, mode, options):
            let object = FilteredLayer(pixels: layers.count == 1 ? layers[0].pixels : merged(layers), mode: .normal)
            let shadow = FilteredLayer(pixels: shadow(of: object.pixels, color, radius, offset, options, filter, paintAlpha: paintAlpha), mode: mode)
            if options.contains(.shadowOnly) { return [shadow] }
            return options.contains(.shadowAbove) ? [object, shadow] : [shadow, object]
        }
    }

    private func blur(_ source: Pixels, _ radius: CGFloat, _ opaque: Bool, _ filter: CanvasFilter) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        var result = source
        let sigma = deviations(radius, filter)
        for channel in 0..<4 {
            let plane = blurred((0..<source.rect.count).map { Float(source.data[$0 * 4 + channel]) }, width, height, sigma: sigma)
            for index in 0..<source.rect.count { result.data[index * 4 + channel] = UInt8(min(255, max(0, plane[index].rounded()))) }
        }
        guard opaque else { return result }
        for index in 0..<source.rect.count {
            let a = Int(result.data[index * 4 + 3])
            guard a > 0 else { continue }
            for channel in 0..<3 {
                result.data[index * 4 + channel] = UInt8(min(255, (Int(result.data[index * 4 + channel]) * 255 + a / 2) / a))
            }
            result.data[index * 4 + 3] = 255
        }
        return result
    }

    private func shadow(of source: Pixels, _ color: Color, _ radius: CGFloat, _ offset: CGSize, _ options: ShadowOptions,
                        _ filter: CanvasFilter, paintAlpha: Double) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        var mask = (0..<source.rect.count).map { Float(source.data[$0 * 4 + 3]) }
        if options.contains(.invertsAlpha) {
            let full = Float(paintAlpha * 255)
            mask = mask.map { max(0, full - $0) }
        }
        mask = blurred(mask, width, height, sigma: deviations(radius, filter))
        let moved = shadowOffset(offset, filter)
        let tint = components(color, state.environment)
        var shadow = Pixels(source.rect)
        for row in 0..<height {
            for column in 0..<width {
                let x = column - moved.x, y = row - moved.y
                // Beyond the region the mask goes on as at its edge.
                let alpha = Double(mask[min(height - 1, max(0, y)) * width + min(width - 1, max(0, x))]) * tint.w
                let index = (row * width + column) * 4
                for channel in 0..<3 { shadow.data[index + channel] = UInt8((alpha * tint[channel]).rounded()) }
                shadow.data[index + 3] = UInt8(alpha.rounded())
            }
        }
        return shadow
    }

    /// Layers of one rectangle composited onto a transparent one, in order.
    private func merged(_ layers: [FilteredLayer]) -> Pixels {
        let rect = layers[0].pixels.rect
        guard let context = bitmap(rect.width, rect.height) else { return layers[0].pixels }
        for layer in layers {
            guard let source = bitmap(rect.width, rect.height) else { continue }
            write(layer.pixels, to: source)
            guard let image = source.makeImage() else { nashiUnimplemented("GraphicsContext") }
            context.setBlendMode(layer.mode.cgBlendMode)
            context.draw(image, in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height))
        }
        return read(context, rect)
    }

    /// Draws what covers `coverage` of a region in the paint's colors there, through filters, clips,
    /// opacity and the blend mode.
    private func composite(_ paint: Pixels, coverage: [UInt8], paintAlpha: Double) {
        guard !paint.rect.isEmpty else { return }
        let mode = state.blendMode.cgBlendMode
        let opacity = CanvasState.unit(state.opacity, "GraphicsContext.opacity")
        // The clip over the paint's rectangle, none of it outside the layer.
        let clip: [UInt8]? = state.mask.map { mask in
            var values = [UInt8](repeating: 0, count: paint.rect.count)
            let area = paint.rect.intersection(surface.pixelBounds)
            for row in area.y..<area.y + area.height {
                for column in area.x..<area.x + area.width {
                    values[(row - paint.rect.y) * paint.rect.width + column - paint.rect.x] = mask[row * surface.width + column]
                }
            }
            return values
        }
        if state.filters.isEmpty {
            let weights = clip.map { zip($0, coverage).map(product) } ?? coverage
            surface.composite(paint, coverage: weights, mode: mode, alpha: opacity)
            return
        }
        var drawn = paint
        for index in 0..<paint.rect.count {
            for channel in 0..<4 { drawn.data[index * 4 + channel] = product(drawn.data[index * 4 + channel], coverage[index]) }
        }
        // The filter added last acts first (SwiftUI/Canvas/filter_later_drawing_order).
        var layers = [FilteredLayer(pixels: drawn, mode: .normal)]
        var apart = false
        for filter in state.filters.reversed() {
            layers = apply(filter, to: layers, paintAlpha: paintAlpha)
            if case let .shadow(_, _, _, shadowMode, options) = filter.filter.kind, options.contains(.disablesGroup) {
                // Composited apart, each takes the context's mode and opacity by itself.
                guard shadowMode == .normal else { nashiUnimplemented("GraphicsContext.ShadowOptions.disablesGroup") }
                apart = true
            }
        }
        for layer in apart ? layers.map(\.pixels) : [merged(layers)] {
            surface.composite(layer, coverage: clip, mode: mode, alpha: opacity)
        }
    }

    @MainActor internal func draw(_ path: Path, _ operation: ShapeOperation, _ shading: Shading) {
        guard let edges = path.paintedEdges(operation) else { return }
        let device = surface.device(state.transform)
        guard device.isInvertible else { return }
        let bounds = CGRect(x: edges.minX, y: edges.minY, width: edges.maxX - edges.minX, height: edges.maxY - edges.minY)
        let area = region(of: bounds)
        guard !area.isEmpty else { return }
        var geometry = path.boundingRect
        if case .stroke(let style) = operation { geometry = geometry.insetBy(dx: -style.lineWidth / 2, dy: -style.lineWidth / 2) }
        note(geometry)
        let coverage = surface.coverage(of: path, operation, device: device, region: area)
        let (pixels, alpha) = colors(paint(shading, bounds: path.boundingRect), device: device, region: area)
        composite(pixels, coverage: coverage, paintAlpha: alpha)
    }

    /// A layer drawn as one object.
    @MainActor internal func draw(_ layer: CanvasSurface) {
        let area = surface.pixelBounds
        surface.note(layer.drawn.intersection(state.clipBounds),
                     filtered: !state.filters.isEmpty || layer.drawnThroughFilter)
        // A transform without an inverse leaves a layer drawn under it with no area.
        guard !area.isEmpty, state.transform.isInvertible else { return }
        let pixels = layer.pixels()
        guard !state.filters.isEmpty else {
            // Without filters the layer lies where its pixels are.
            composite(pixels, coverage: [UInt8](repeating: 255, count: area.count), paintAlpha: 1)
            return
        }
        let grown = region(of: surface.bounds.applying(state.transform.inverted()))
        var padded = Pixels(grown)
        for row in area.intersection(grown).y..<area.intersection(grown).y + area.intersection(grown).height {
            let from = row * area.width * 4, to = ((row - grown.y) * grown.width - grown.x) * 4
            padded.data.replaceSubrange(to..<to + area.width * 4, with: pixels.data[from..<from + area.width * 4])
        }
        composite(padded, coverage: [UInt8](repeating: 255, count: grown.count), paintAlpha: 1)
    }

    /// Draws `draw`'s user-space drawing of `rect` as it is, or as the mask of a shading.
    @MainActor private func drawObject(in rect: CGRect, shading: Shading?, _ draw: (CGContext) -> Void) {
        let device = surface.device(state.transform)
        guard [rect.minX, rect.minY, rect.width, rect.height].allSatisfy(\.isFinite) else {
            nashiUnimplemented("GraphicsContext.draw(_:in:style:)")
        }
        guard device.isInvertible else { return }
        note(rect)
        let area = region(of: rect)
        guard let context = surface.drawingContext(device, region: area) else { return }
        draw(context)
        var pixels = read(context, area)
        let coverage = alpha(pixels)
        var paintAlpha = 1.0
        if let shading {
            (pixels, paintAlpha) = colors(paint(shading, bounds: rect), device: device, region: area)
        } else {
            // The colors apart from the coverage.
            for index in 0..<area.count where coverage[index] > 0 {
                let a = Int(pixels.data[index * 4 + 3])
                for channel in 0..<4 { pixels.data[index * 4 + channel] = UInt8(min(255, (Int(pixels.data[index * 4 + channel]) * 255 + a / 2) / a)) }
            }
        }
        composite(pixels, coverage: coverage, paintAlpha: paintAlpha)
    }

    @MainActor internal func drawImage(_ image: ResolvedImage, in rect: CGRect, style: FillStyle) {
        guard style.isAntialiased else { nashiUnimplemented("GraphicsContext.draw(_:in:style:)") }
        drawObject(in: rect, shading: image.shading) { context in
            UIGraphicsPushContext(context)
            defer { UIGraphicsPopContext() }
            UITraitCollection(userInterfaceStyle: state.environment.colorScheme == .dark ? .dark : .light).performAsCurrent {
                image.image.draw(in: rect)
            }
        }
    }

    @MainActor internal func drawText(_ text: ResolvedText, in rect: CGRect) {
        guard !text.content.isEmpty else { return }
        let lines = Text.layout(text.content, font: text.font, face: text.face, proposal: rect.size,
                                alignment: text.alignment, direction: text.direction).lines
        // What has a color of its own keeps it.
        let shading = text.own.map { Shading.color(Color(state.environment.foregroundColor(own: $0))) } ?? text.shading
        // Glyphs may reach past their lines.
        let bounds = lines.reduce(rect) { $0.union($1.1.offsetBy(dx: rect.minX, dy: rect.minY)) }
            .insetBy(dx: -text.font.pointSize / 2, dy: -text.font.pointSize / 2)
        let device = surface.device(state.transform)
        guard [rect.minX, rect.minY].allSatisfy(\.isFinite) else { nashiUnimplemented("GraphicsContext.draw(_:in:)") }
        guard device.isInvertible else { return }
        note(rect)
        let area = region(of: bounds)
        guard let context = surface.drawingContext(device, region: area) else { return }
        context.setFillColor(CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [1, 1, 1, 1])!)
        Text.fillGlyphs(lines, font: text.font, face: text.face, origin: rect.origin, downward: true, in: context)
        let (pixels, paintAlpha) = colors(paint(shading, bounds: rect), device: device, region: area)
        composite(pixels, coverage: alpha(read(context, area)), paintAlpha: paintAlpha)
    }
}

extension GraphicsContext.BlendMode {
    internal var cgBlendMode: CGBlendMode {
        guard let raw = Int32(exactly: rawValue), (0...27).contains(raw), let mode = CGBlendMode(rawValue: raw) else {
            nashiUnimplemented("GraphicsContext.BlendMode.init(rawValue:)")
        }
        return mode
    }
}

/// Three box blurs, which approximate a Gaussian of this deviation in pixels
/// (https://www.w3.org/TR/SVG11/filters.html#feGaussianBlurElement); the edges are held beyond.
private func blurred(_ plane: [Float], _ width: Int, _ height: Int, sigma: (x: Double, y: Double)) -> [Float] {
    // Each box as the distances it reaches back and ahead; none for a deviation too small to spread.
    func boxes(_ sigma: Double) -> [(Int, Int)] {
        let size = Int((sigma * 3 * (2 * Double.pi).squareRoot() / 4 + 0.5).rounded(.down))
        guard size > 1 else { return [] }
        let half = size / 2
        return size % 2 == 1 ? [(half, half), (half, half), (half, half)] : [(half, half - 1), (half - 1, half), (half, half)]
    }
    var result = plane
    var line = [Float]()
    func pass(_ boxes: [(Int, Int)], start: Int, step: Int, count: Int) {
        for (back, ahead) in boxes {
            line = (0..<count).map { result[start + $0 * step] }
            func value(_ index: Int) -> Float { line[min(count - 1, max(0, index))] }
            var sum: Float = 0
            for index in -back...ahead { sum += value(index) }
            let length = Float(back + ahead + 1)
            for index in 0..<count {
                result[start + index * step] = sum / length
                sum += value(index + ahead + 1) - value(index - back)
            }
        }
    }
    let across = boxes(sigma.x), down = boxes(sigma.y)
    for row in 0..<height { pass(across, start: row * width, step: 1, count: width) }
    for column in 0..<width { pass(down, start: column, step: width, count: height) }
    return result
}
