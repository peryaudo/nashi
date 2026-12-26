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

/// Core Graphics here draws an image into no wider bitmap (CGContext.draw(_:in:byTiling:)).
private let widestDrawnInto = 16_384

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

/// Where a layer lies: its size, and the pixels it has.
internal struct CanvasGeometry: Sendable {
    let size: CGSize
    let scale: CGFloat
    let width, height: Int

    init(size: CGSize, scale: CGFloat) {
        let columns = (size.width * scale).rounded(), rows = (size.height * scale).rounded()
        // A bound on the memory of one layer, not an oracle limit.
        guard columns >= 0, rows >= 0, columns * rows <= CGFloat(1 << 25) else { nashiUnimplemented("Canvas size") }
        (self.size, self.scale, width, height) = (size, scale, Int(columns), Int(rows))
    }

    var bounds: CGRect { CGRect(origin: .zero, size: size) }
    var pixelBounds: PixelRect { PixelRect(x: 0, y: 0, width: width, height: height) }

    /// From user space to device pixels.
    func device(_ transform: CGAffineTransform) -> CGAffineTransform {
        guard transform.isFinite else { nashiUnimplemented("GraphicsContext.transform") }
        return transform.concatenating(CGAffineTransform(scaleX: scale, y: scale))
    }

    /// A bitmap of `region` that draws in user space.
    func drawingContext(_ device: CGAffineTransform, region: PixelRect) -> CGContext? {
        guard let context = bitmap(region.width, region.height) else { return nil }
        context.concatenate(device
            .concatenating(CGAffineTransform(translationX: -CGFloat(region.x), y: -CGFloat(region.y)))
            .concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: CGFloat(region.height))))
        return context
    }

    private func add(_ path: Path, to context: CGContext) {
        for element in path.elements {
            switch element {
            case .move(let p): context.move(to: p)
            case .line(let p): context.addLine(to: p)
            case .quadCurve(let p, let c): context.addQuadCurve(to: p, control: c)
            case .curve(let p, let a, let b): context.addCurve(to: p, control1: a, control2: b)
            case .closeSubpath: context.closePath()
            }
        }
    }

    /// One pixel of `region` that draws in user space: what a drawing that is painted later would trap
    /// on is tried in it at the call.
    func probe(_ device: CGAffineTransform, region: PixelRect) -> CGContext? {
        guard !region.isEmpty else { return nil }
        return drawingContext(device, region: PixelRect(x: region.x, y: region.y, width: 1, height: 1))
    }

    /// Traps, as painting the fill of the path would, on coordinates Core Graphics refuses.
    func checkFill(of path: Path, _ style: FillStyle, device: CGAffineTransform, region: PixelRect) {
        guard path.paintedEdges(.fill(style)) != nil, device.isInvertible,
              let context = probe(device, region: region) else { return }
        add(path, to: context)
    }

    /// How much of each pixel of `region` the filled or stroked path covers.
    func coverage(of path: Path, _ operation: ShapeOperation, device: CGAffineTransform, region: PixelRect) -> [UInt8] {
        let none = [UInt8](repeating: 0, count: region.count)
        // A transform without an inverse leaves no area.
        guard path.paintedEdges(operation) != nil, device.isInvertible,
              let context = drawingContext(device, region: region) else { return none }
        add(path, to: context)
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
}

/// One drawing into a layer's pixels, with all it was drawn with.
internal struct CanvasOperation {
    /// The clip it draws through, whose mask is made while the layer is painted.
    let clip: CanvasClip?
    let paint: @MainActor (CanvasBitmap, _ mask: [UInt8]?) -> Void
}

/// The layer that contexts draw into; copies of a context share it. It keeps what was drawn, in
/// order, and makes no pixel of it.
@usableFromInline internal final class CanvasSurface {
    let geometry: CanvasGeometry
    private(set) var operations: [CanvasOperation] = []
    /// The bytes of pixels, made at their call, that the operations and their clips hold.
    private(set) var held = 0
    /// The bounds, in the canvas' coordinates, of the geometry drawn into the layer.
    private(set) var drawn = CGRect.null
    private(set) var drawnThroughFilter = false

    init(size: CGSize, scale: CGFloat) { geometry = CanvasGeometry(size: size, scale: scale) }

    func hold(_ bytes: Int) { held += bytes }

    /// Keeps an operation. Where more pixels are held than two layers have, what is kept is painted
    /// into one, so that a list takes no more memory than a few of them.
    @MainActor func record(clip: CanvasClip?, holding bytes: Int = 0,
                           _ paint: @escaping @MainActor (CanvasBitmap, [UInt8]?) -> Void) {
        operations.append(CanvasOperation(clip: clip, paint: paint))
        hold(bytes)
        guard held > geometry.width * geometry.height * 8 else { return }
        let pixels = CanvasBitmap(geometry, painting: operations).pixels()
        operations = [CanvasOperation(clip: nil) { bitmap, _ in bitmap.fill(with: pixels) }]
        held = pixels.data.count
    }

    /// The image of what has been drawn so far; nil for a layer without pixels.
    @MainActor func picture() -> LazyPicture? {
        let geometry = geometry, operations = operations
        guard geometry.width > 0, geometry.height > 0 else { return nil }
        return LazyPicture(scale: geometry.scale) {
            guard let image = CanvasBitmap(geometry, painting: operations).image() else { nashiUnimplemented("Canvas") }
            return image
        }
    }

    func note(_ bounds: CGRect, filtered: Bool) {
        drawn = drawn.union(bounds)
        if filtered && !bounds.isNull { drawnThroughFilter = true }
    }
}

/// The pixels of a layer.
internal final class CanvasBitmap {
    private let width, height: Int
    let pixelBounds: PixelRect
    private let context: CGContext?

    @MainActor init(_ geometry: CanvasGeometry, painting operations: [CanvasOperation]) {
        (width, height, pixelBounds) = (geometry.width, geometry.height, geometry.pixelBounds)
        context = bitmap(width, height)
        var masks = ClipMasks(operations)
        for operation in operations { operation.paint(self, operation.clip.map { masks.take($0) }) }
    }

    /// Takes the pixels of a whole layer.
    func fill(with pixels: Pixels) {
        if let context { write(pixels, to: context) }
    }

    func image() -> CGImage? { context?.makeImage() }

    func pixels() -> Pixels {
        guard let context else { return Pixels(pixelBounds) }
        return read(context, pixelBounds)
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
    let mode: CGBlendMode
}

/// What a copy of a context has of its own.
@usableFromInline internal struct CanvasState {
    var environment: EnvironmentValues
    var opacity = 1.0
    var blendMode = GraphicsContext.BlendMode.normal
    var transform = CGAffineTransform.identity
    var filters: [CanvasFilter] = []
    /// Nil where nothing is clipped.
    var clip: CanvasClip?
    /// The bounds of the clips, in the canvas' coordinates.
    var clipBounds: CGRect
    var clipBoundsKnown = true

    init(environment: EnvironmentValues, bounds: CGRect) {
        self.environment = environment
        clipBounds = bounds
    }

    /// Narrows the clip by a mask of one value for each pixel of the layer.
    mutating func clip(with mask: @escaping @MainActor () -> [UInt8]) {
        clip = CanvasClip(clip, mask)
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

/// The clips of a context: those before, and the mask that narrows them.
@usableFromInline internal final class CanvasClip {
    private(set) var earlier: CanvasClip?
    let mask: @MainActor () -> [UInt8]

    init(_ earlier: CanvasClip?, _ mask: @escaping @MainActor () -> [UInt8]) {
        (self.earlier, self.mask) = (earlier, mask)
    }

    deinit {
        // Released in a loop, as it is made: there may be any number of clips.
        var rest = earlier
        earlier = nil
        while isKnownUniquelyReferenced(&rest) {
            let after = rest!.earlier
            rest!.earlier = nil
            rest = after
        }
    }

    /// The mask `added` narrows `before` to.
    static func narrow(_ before: [UInt8]?, by added: [UInt8]) -> [UInt8] {
        before.map { zip($0, added).map(product) } ?? added
    }

    /// The whole mask, for one who needs it at once.
    @MainActor var values: [UInt8] {
        var masks = ClipMasks([CanvasOperation(clip: self) { _, _ in }])
        return masks.take(self)
    }
}

/// The masks of the clips that operations draw through, made in their order. Each is kept while a
/// later operation or clip needs it, and no longer.
private struct ClipMasks {
    private var uses: [ObjectIdentifier: Int] = [:]
    private var made: [ObjectIdentifier: [UInt8]] = [:]

    init(_ operations: [CanvasOperation]) {
        for operation in operations {
            var next = operation.clip
            while let clip = next {
                let id = ObjectIdentifier(clip)
                uses[id, default: 0] += 1
                // A clip seen before has counted the one before it.
                next = uses[id] == 1 ? clip.earlier : nil
            }
        }
    }

    /// The mask for one operation.
    @MainActor mutating func take(_ clip: CanvasClip) -> [UInt8] {
        var chain = [CanvasClip]()
        var next: CanvasClip? = clip
        while let current = next, made[ObjectIdentifier(current)] == nil {
            chain.append(current)
            next = current.earlier
        }
        var values = next.flatMap { made[ObjectIdentifier($0)] }
        var before = next
        for current in chain.reversed() {
            let mask = current.mask()
            values = CanvasClip.narrow(values, by: mask)
            if let before { release(before) }
            made[ObjectIdentifier(current)] = values
            before = current
        }
        release(clip)
        return values!
    }

    private mutating func release(_ clip: CanvasClip) {
        let id = ObjectIdentifier(clip)
        uses[id]! -= 1
        if uses[id] == 0 { made[id] = nil }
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

    /// Tells the surface what an operation on a user-space rectangle draws within the clips.
    private func note(_ bounds: CGRect) {
        surface.note(bounds.applying(state.transform).intersection(state.clipBounds), filtered: !state.filters.isEmpty)
    }

    /// The pixels an operation on `bounds` has to make: with filters, all that can reach the layer.
    private func region(of bounds: CGRect) -> PixelRect {
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        var found = geometry.pixelRect(of: bounds, device: device)
        guard !state.filters.isEmpty else { return found.intersection(geometry.pixelBounds) }
        let reach = state.filters.reduce(0) { $0 + self.reach($1) }
        // An inverted shadow reaches wherever there is nothing.
        let everywhere = state.filters.contains {
            if case let .shadow(_, _, _, _, options) = $0.filter.kind { return options.contains(.invertsAlpha) }
            if case let .blur(_, opaque) = $0.filter.kind { return opaque }
            return false
        }
        if everywhere { return geometry.pixelBounds.expanded(by: reach) }
        found = found.expanded(by: reach).intersection(geometry.pixelBounds.expanded(by: reach))
        return found
    }

    /// The standard deviations in pixels, across and down, of a filter's `radius` under the transform
    /// the filter was added under.
    private func deviations(_ radius: CGFloat, _ filter: CanvasFilter) -> (x: Double, y: Double) {
        guard radius > 0 else { return (0, 0) }
        let t = filter.transform, scale = surface.geometry.scale
        let x = radius * scale * hypot(t.a, t.c), y = radius * scale * hypot(t.b, t.d)
        // A shear, or unequal scales that are then turned, would blur along other axes than these.
        guard t.isFinite, abs(t.a * t.b + t.c * t.d) <= 1e-9 * hypot(t.a, t.c) * hypot(t.b, t.d), x <= 1024, y <= 1024 else {
            nashiUnimplemented("GraphicsContext.addFilter(_:options:)")
        }
        return (Double(x), Double(y))
    }

    /// A shadow's offset in pixels, by the transform the shadow was added under.
    private func shadowOffset(_ offset: CGSize, _ filter: CanvasFilter) -> (x: Int, y: Int) {
        guard offset != .zero else { return (0, 0) }
        let t = filter.transform, scale = surface.geometry.scale
        let x = ((offset.width * t.a + offset.height * t.c) * scale).rounded()
        let y = ((offset.width * t.b + offset.height * t.d) * scale).rounded()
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

    /// Traps at the call where painting would: compositing draws into the layer, and merging the
    /// layers of a filtered drawing into a bitmap of its region.
    private func requireDrawable(_ area: PixelRect, merges: Bool) {
        let geometry = surface.geometry
        if geometry.width > widestDrawnInto && !area.intersection(geometry.pixelBounds).isEmpty
            || merges && area.width > widestDrawnInto {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
    }

    /// How something drawn now over `area` lies on the layer: through the filters, the last added first
    /// (SwiftUI/Canvas/filter_later_drawing_order), the clips, the opacity and the blend mode.
    @MainActor private func composition(paintAlpha: Double, over area: PixelRect) -> Composition {
        let mode = state.blendMode.cgBlendMode
        let opacity = CanvasState.unit(state.opacity, "GraphicsContext.opacity")
        var apart = false
        let filters = state.filters.reversed().map { filter -> PreparedFilter in
            switch filter.filter.kind {
            case let .blur(radius, opaque):
                return .blur(deviations(radius, filter), opaque: opaque)
            case let .shadow(color, radius, offset, shadowMode, options):
                let tint = components(color, state.environment)
                if options.contains(.disablesGroup) {
                    // Composited apart, each takes the context's mode and opacity by itself.
                    guard shadowMode == .normal else { nashiUnimplemented("GraphicsContext.ShadowOptions.disablesGroup") }
                    apart = true
                }
                return .shadow(tint, deviations(radius, filter), moved: shadowOffset(offset, filter),
                               mode: shadowMode.cgBlendMode, options: options)
            }
        }
        // Only a single layer composited apart is not merged.
        requireDrawable(area, merges: !filters.isEmpty && (!apart || filters.count > 1))
        return Composition(filters: filters, apart: apart, mode: mode, opacity: opacity,
                           paintAlpha: paintAlpha)
    }

    @MainActor internal func draw(_ path: Path, _ operation: ShapeOperation, _ shading: Shading) {
        guard let edges = path.paintedEdges(operation) else { return }
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        guard device.isInvertible else { return }
        let bounds = CGRect(x: edges.minX, y: edges.minY, width: edges.maxX - edges.minX, height: edges.maxY - edges.minY)
        let area = region(of: bounds)
        guard !area.isEmpty else { return }
        var drawn = path.boundingRect
        switch operation {
        case .fill(let style):
            geometry.checkFill(of: path, style, device: device, region: area)
        case .stroke(let style):
            drawn = drawn.insetBy(dx: -style.lineWidth / 2, dy: -style.lineWidth / 2)
            // What Core Graphics refuses of a stroke, it refuses here: one pixel of it is made at once.
            _ = geometry.coverage(of: path, operation, device: device, region: PixelRect(x: area.x, y: area.y, width: 1, height: 1))
        }
        note(drawn)
        let paint = paint(shading, bounds: path.boundingRect)
        let composition = composition(paintAlpha: paint.alpha, over: area)
        surface.record(clip: state.clip) { bitmap, mask in
            let coverage = geometry.coverage(of: path, operation, device: device, region: area)
            composition.composite(colors(paint, device: device, region: area), coverage: coverage, through: mask, onto: bitmap)
        }
    }

    /// A layer drawn as one object.
    @MainActor internal func draw(_ layer: CanvasSurface) {
        let area = surface.geometry.pixelBounds
        surface.note(layer.drawn.intersection(state.clipBounds),
                     filtered: !state.filters.isEmpty || layer.drawnThroughFilter)
        // A transform without an inverse leaves a layer drawn under it with no area.
        guard !area.isEmpty, state.transform.isInvertible else { return }
        // Without filters the layer lies where its pixels are.
        let grown = state.filters.isEmpty ? area : region(of: surface.geometry.bounds.applying(state.transform.inverted()))
        guard !grown.isEmpty else { return }
        let composition = composition(paintAlpha: 1, over: grown)
        let geometry = layer.geometry, operations = layer.operations
        surface.record(clip: state.clip, holding: layer.held) { bitmap, mask in
            var pixels = CanvasBitmap(geometry, painting: operations).pixels()
            if !composition.filters.isEmpty {
                var padded = Pixels(grown)
                let shared = area.intersection(grown)
                for row in shared.y..<shared.y + shared.height {
                    let from = row * area.width * 4, to = ((row - grown.y) * grown.width - grown.x) * 4
                    padded.data.replaceSubrange(to..<to + area.width * 4, with: pixels.data[from..<from + area.width * 4])
                }
                pixels = padded
            }
            composition.composite(pixels, coverage: [UInt8](repeating: 255, count: pixels.rect.count), through: mask, onto: bitmap)
        }
    }

    /// Draws `draw`'s user-space drawing of `rect` as it is, or as the mask of a shading. `deferred`,
    /// `draw` runs when the layer is painted, and at the call only for the pixel at the middle, so that
    /// it traps there; it must call no code of the app.
    @MainActor private func drawObject(in rect: CGRect, shading: Shading?, deferred: Bool,
                                       _ draw: @escaping @MainActor (CGContext) -> Void) {
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        guard [rect.minX, rect.minY, rect.width, rect.height].allSatisfy(\.isFinite) else {
            nashiUnimplemented("GraphicsContext.draw(_:in:style:)")
        }
        guard device.isInvertible else { return }
        note(rect)
        let area = region(of: rect)
        guard !area.isEmpty else { return }
        let object: @MainActor () -> Pixels = {
            guard let context = geometry.drawingContext(device, region: area) else { return Pixels(area) }
            draw(context)
            return read(context, area)
        }
        let made = deferred ? nil : object()
        if deferred {
            let middle = geometry.pixelRect(of: CGRect(x: rect.midX, y: rect.midY, width: 0, height: 0), device: device)
            // `pixelRect` leaves a pixel around: the middle itself is the next one in.
            if let context = geometry.probe(device, region: PixelRect(x: middle.x + 1, y: middle.y + 1, width: 1, height: 1)) {
                draw(context)
            }
        }
        let paint = shading.map { self.paint($0, bounds: rect) }
        // The image is drawn into a bitmap of the whole region, of which the call tries one pixel.
        requireDrawable(area, merges: true)
        let composition = composition(paintAlpha: paint?.alpha ?? 1, over: area)
        surface.record(clip: state.clip, holding: made?.data.count ?? 0) { bitmap, mask in
            var pixels = made ?? object()
            let coverage = alpha(pixels)
            if let paint {
                pixels = colors(paint, device: device, region: area)
            } else {
                // The colors apart from the coverage.
                for index in 0..<area.count where coverage[index] > 0 {
                    let a = Int(pixels.data[index * 4 + 3])
                    for channel in 0..<4 { pixels.data[index * 4 + channel] = UInt8(min(255, (Int(pixels.data[index * 4 + channel]) * 255 + a / 2) / a)) }
                }
            }
            composition.composite(pixels, coverage: coverage, through: mask, onto: bitmap)
        }
    }

    @MainActor internal func drawImage(_ image: ResolvedImage, in rect: CGRect, style: FillStyle) {
        guard style.isAntialiased else { nashiUnimplemented("GraphicsContext.draw(_:in:style:)") }
        let source = image.image
        let dark = state.environment.colorScheme == .dark
        // An app's subclass draws by its own code, and an animated or capped image may trap.
        let plain = type(of: source) == UIImage.self && source.images == nil && source.capInsets == .zero
        drawObject(in: rect, shading: image.shading, deferred: plain) { context in
            UIGraphicsPushContext(context)
            defer { UIGraphicsPopContext() }
            UITraitCollection(userInterfaceStyle: dark ? .dark : .light).performAsCurrent {
                source.draw(in: rect)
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
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        guard [rect.minX, rect.minY].allSatisfy(\.isFinite) else { nashiUnimplemented("GraphicsContext.draw(_:in:)") }
        guard device.isInvertible else { return }
        note(rect)
        let area = region(of: bounds)
        guard !area.isEmpty else { return }
        let (font, face) = (text.font, text.face)
        let fill: @MainActor (CGContext) -> Void = { context in
            context.setFillColor(CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [1, 1, 1, 1])!)
            Text.fillGlyphs(lines, font: font, face: face, origin: rect.origin, downward: true, in: context)
        }
        // A character without a glyph, or an outline Core Graphics refuses, traps here.
        if let context = geometry.probe(device, region: area) { fill(context) }
        let paint = paint(shading, bounds: rect)
        let composition = composition(paintAlpha: paint.alpha, over: area)
        surface.record(clip: state.clip) { bitmap, mask in
            guard let context = geometry.drawingContext(device, region: area) else { return }
            fill(context)
            composition.composite(colors(paint, device: device, region: area), coverage: alpha(read(context, area)), through: mask, onto: bitmap)
        }
    }
}

extension CanvasPaint {
    /// Its alpha where it is one color.
    fileprivate var alpha: Double {
        if case .solid(let color) = self { return color.w }
        return 1
    }
}

/// The paint's premultiplied colors over a region.
private func colors(_ paint: CanvasPaint, device: CGAffineTransform, region: PixelRect) -> Pixels {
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
    case .varying(let color):
        let inverse = device.inverted()
        for row in 0..<region.height {
            for column in 0..<region.width {
                let pixel = CGPoint(x: CGFloat(region.x + column) + 0.5, y: CGFloat(region.y + row) + 0.5)
                set(row * region.width + column, bytes(color(pixel.applying(inverse))))
            }
        }
    }
    return result
}

/// A filter with what it takes from the context it was added to and drawn with.
private enum PreparedFilter {
    case blur((x: Double, y: Double), opaque: Bool)
    case shadow(RGBA, (x: Double, y: Double), moved: (x: Int, y: Int), mode: CGBlendMode, options: GraphicsContext.ShadowOptions)
}

/// How one drawing is put on its layer, as the context was when it drew.
private struct Composition {
    let filters: [PreparedFilter]
    let apart: Bool
    let mode: CGBlendMode
    let opacity: Double
    let paintAlpha: Double

    /// Draws what covers `coverage` of a region in the paint's colors there, as far as the mask of the
    /// whole layer lets it.
    func composite(_ paint: Pixels, coverage: [UInt8], through clip: [UInt8]?, onto bitmap: CanvasBitmap) {
        let bounds = bitmap.pixelBounds
        // The clip over the paint's rectangle, none of it outside the layer.
        let mask: [UInt8]? = clip.map { mask in
            var values = [UInt8](repeating: 0, count: paint.rect.count)
            let area = paint.rect.intersection(bounds)
            for row in area.y..<area.y + area.height {
                for column in area.x..<area.x + area.width {
                    values[(row - paint.rect.y) * paint.rect.width + column - paint.rect.x] = mask[row * bounds.width + column]
                }
            }
            return values
        }
        if filters.isEmpty {
            let weights = mask.map { zip($0, coverage).map(product) } ?? coverage
            bitmap.composite(paint, coverage: weights, mode: mode, alpha: opacity)
            return
        }
        var drawn = paint
        for index in 0..<paint.rect.count {
            for channel in 0..<4 { drawn.data[index * 4 + channel] = product(drawn.data[index * 4 + channel], coverage[index]) }
        }
        var layers = [FilteredLayer(pixels: drawn, mode: .normal)]
        for filter in filters { layers = apply(filter, to: layers) }
        for layer in apart ? layers.map(\.pixels) : [merged(layers)] {
            bitmap.composite(layer, coverage: mask, mode: mode, alpha: opacity)
        }
    }

    /// The layers that filtered layers of one object become, bottom first. A blur takes each by itself,
    /// a shadow takes them as one object.
    private func apply(_ filter: PreparedFilter, to layers: [FilteredLayer]) -> [FilteredLayer] {
        switch filter {
        case let .blur(sigma, opaque):
            return layers.map { FilteredLayer(pixels: blur($0.pixels, sigma, opaque), mode: $0.mode) }
        case let .shadow(tint, sigma, moved, mode, options):
            let object = FilteredLayer(pixels: layers.count == 1 ? layers[0].pixels : merged(layers), mode: .normal)
            let shadow = FilteredLayer(pixels: shadow(of: object.pixels, tint, sigma, moved, options), mode: mode)
            if options.contains(.shadowOnly) { return [shadow] }
            return options.contains(.shadowAbove) ? [object, shadow] : [shadow, object]
        }
    }

    private func blur(_ source: Pixels, _ sigma: (x: Double, y: Double), _ opaque: Bool) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        var result = source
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

    private func shadow(of source: Pixels, _ tint: RGBA, _ sigma: (x: Double, y: Double), _ moved: (x: Int, y: Int),
                        _ options: GraphicsContext.ShadowOptions) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        var mask = (0..<source.rect.count).map { Float(source.data[$0 * 4 + 3]) }
        if options.contains(.invertsAlpha) {
            let full = Float(paintAlpha * 255)
            mask = mask.map { max(0, full - $0) }
        }
        mask = blurred(mask, width, height, sigma: sigma)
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
            context.setBlendMode(layer.mode)
            context.draw(image, in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height))
        }
        return read(context, rect)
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
