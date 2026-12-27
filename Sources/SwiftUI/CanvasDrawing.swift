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

/// Premultiplied RGBA pixels of a rectangle, a word each.
internal struct Pixels {
    var rect: PixelRect
    var data: [UInt32]

    init(_ rect: PixelRect) {
        self.rect = rect
        data = [UInt32](repeating: 0, count: rect.count)
    }
    init(_ rect: PixelRect, _ data: [UInt32]) {
        (self.rect, self.data) = (rect, data)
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
    guard !rect.isEmpty else { return result }
    let bytes = context.data!, stride = context.bytesPerRow
    result.data.withUnsafeMutableBytes { target in
        for row in 0..<rect.height {
            (target.baseAddress! + row * rect.width * 4).copyMemory(from: bytes + row * stride, byteCount: rect.width * 4)
        }
    }
    return result
}

/// The alpha byte of each pixel of the bitmap.
private func alphas(_ context: CGContext, _ rect: PixelRect) -> [UInt8] {
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self), stride = context.bytesPerRow
    return [UInt8](unsafeUninitializedCapacity: rect.count) { result, count in
        for row in 0..<rect.height {
            for column in 0..<rect.width { result[row * rect.width + column] = bytes[row * stride + column * 4 + 3] }
        }
        count = rect.count
    }
}

private func write(_ pixels: Pixels, to context: CGContext) {
    guard !pixels.rect.isEmpty else { return }
    let bytes = context.data!, stride = context.bytesPerRow, width = pixels.rect.width * 4
    pixels.data.withUnsafeBytes { source in
        for row in 0..<pixels.rect.height {
            (bytes + row * stride).copyMemory(from: source.baseAddress! + row * width, byteCount: width)
        }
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
        context.concatenate(bitmapTransform(device, region: region))
        return context
    }

    fileprivate func bitmapTransform(_ device: CGAffineTransform, region: PixelRect) -> CGAffineTransform {
        device
            .concatenating(CGAffineTransform(translationX: -CGFloat(region.x), y: -CGFloat(region.y)))
            .concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: CGFloat(region.height)))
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

    /// Checks the same coordinates as adding the path to the trial bitmap.
    func checkFill(of path: Path, coordinateLimit: CGFloat, device: CGAffineTransform, region: PixelRect) {
        guard device.isInvertible, !region.isEmpty else { return }
        let transform = bitmapTransform(device, region: PixelRect(x: region.x, y: region.y, width: 1, height: 1))
            .concatenating(.identity)
        // If each term fits within a quarter of the finite range, their sums cannot overflow.
        let limit = CGFloat.greatestFiniteMagnitude / 4
        if coordinateLimit * max(abs(transform.a), abs(transform.b), abs(transform.c), abs(transform.d)) <= limit,
           abs(transform.tx) <= limit, abs(transform.ty) <= limit, transform.isFinite { return }

        func finite(_ point: CGPoint) -> Bool {
            let point = point.applying(transform)
            return point.x.isFinite && point.y.isFinite
        }
        var hasPath = false
        for element in path.elements {
            switch element {
            case .move(let point):
                hasPath = hasPath || finite(point)
            case .quadCurve(let end, let control) where hasPath:
                guard finite(control), finite(end) else { nashiUnimplemented("CGContext.addQuadCurve(to:control:)") }
            case .curve(let end, let first, let second) where hasPath:
                guard finite(first), finite(second), finite(end) else {
                    nashiUnimplemented("CGContext.addCurve(to:control1:control2:)")
                }
            default:
                break
            }
        }
    }

    /// How much of each pixel of `region` the filled or stroked path covers.
    /// With `exact` the coverage is that of the path drawn into a bitmap; else a curve's may be a level off.
    func coverage(of path: Path, _ operation: ShapeOperation, device: CGAffineTransform, region: PixelRect,
                  exact: Bool) -> [UInt8] {
        let none = [UInt8](repeating: 0, count: region.count)
        // A transform without an inverse leaves no area.
        guard path.paintedEdges(operation) != nil, device.isInvertible,
              let context = drawingContext(device, region: region) else { return none }
        add(path, to: context)
        if case .fill(let style) = operation, style.isAntialiased {
            return context.nashiFillCoverage(using: style.isEOFilled ? .evenOdd : .winding, exact: exact)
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
        return alphas(context, region)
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

/// What one drawing puts on the layer, made ready apart from the layer.
internal struct CanvasComposite {
    let source: NashiPixelSource
    let rect: PixelRect
    let coverage: [UInt8]?
    let mode: CGBlendMode
    let alpha: Double

    /// Lays a drawing of the normal mode on the rows of a layer that lie within `band`.
    func lay(into bytes: UnsafeMutableRawPointer, stride: Int, within band: PixelRect) {
        let area = rect.intersection(band)
        guard !area.isEmpty else { return }
        // The bytes as drawing an image with this alpha fades them.
        let faded: [UInt8]? = alpha == 1 ? nil : (0..<256).map { UInt8((min(1, max(0, Double($0) / 255 * alpha)) * 255).rounded()) }
        nashiCompositeRows(source, sourceStride: rect.width, sourceStart: (area.y - rect.y) * rect.width + area.x - rect.x,
                           weights: coverage, faded: faded,
                           into: bytes + area.y * stride + area.x * 4, stride: stride, width: area.width, height: area.height)
    }
}

/// How a recorded drawing is made ready; with `exact`, with the arithmetic of `CGContext`.
internal enum CanvasWork {
    /// Needs nothing of the main actor, so that it is made ready beside others.
    case apart(@Sendable (_ exact: Bool) -> [CanvasComposite])
    case inPlace(@MainActor (_ exact: Bool) -> [CanvasComposite])
    /// The pixels of the whole layer, as painted before.
    case whole(Pixels)
}

/// One drawing into a layer's pixels, with all it was drawn with. What it holds was taken from the
/// renderer and is only read.
internal struct CanvasOperation: @unchecked Sendable {
    /// The clip it draws through, whose mask is made while the layer is painted.
    let clip: CanvasClip?
    let work: CanvasWork
}

/// Carries the entries used by a renderer to its next invocation.
private struct CanvasFrameCache<Key: Hashable, Value> {
    private var previous: [Key: Value] = [:]
    private var current: [Key: Value] = [:]

    mutating func value(for key: Key) -> Value? {
        if let value = current[key] { return value }
        guard let value = previous.removeValue(forKey: key) else { return nil }
        current[key] = value
        return value
    }

    mutating func keep(_ value: Value, for key: Key) { current[key] = value }

    mutating func finish() {
        swap(&previous, &current)
        current.removeAll(keepingCapacity: current.capacity / 2 <= previous.count)
    }
}

private struct CanvasGradientKey: Hashable {
    let gradient: Gradient
    let options: UInt32
}

/// The fixed colors resolved for one appearance of a mounted Canvas.
internal final class CanvasResolvedPaints {
    private let traits: (UIUserInterfaceStyle, UIUserInterfaceLevel)
    fileprivate var colors = CanvasFrameCache<Color, RGBA>()
    fileprivate var gradients = CanvasFrameCache<Gradient, [(location: Double, color: RGBA)]>()
    fileprivate var styleRamps = CanvasFrameCache<Gradient, [(location: Double, color: RGBA)]>()
    fileprivate var samplers = CanvasFrameCache<CanvasGradientKey, @Sendable (Double) -> RGBA>()

    init(_ collection: UITraitCollection) {
        traits = (collection.userInterfaceStyle, collection.userInterfaceLevel)
    }

    func matches(_ collection: UITraitCollection) -> Bool {
        traits == (collection.userInterfaceStyle, collection.userInterfaceLevel)
    }

    func finish() {
        colors.finish()
        gradients.finish()
        styleRamps.finish()
        samplers.finish()
    }
}

/// The successful validation trials of a mounted Canvas and its layers.
internal final class CanvasTrials {
    private struct TextLine: Hashable {
        let bytes: [UInt8]
        let frame: [UInt64]
    }

    private struct TextTrial: Hashable {
        let font: TextFaceKey
        let placement: [UInt64]
        let lines: [TextLine]
    }

    private struct ImageKey: Hashable {
        let identity: ObjectIdentifier
        let placement: [UInt64]
    }

    private struct ImageTrial {
        weak var image: UIImage?
    }

    private var images = CanvasFrameCache<ImageKey, ImageTrial>()
    private var strokes = CanvasFrameCache<[UInt64], Bool>()
    private var texts = CanvasFrameCache<TextTrial, Bool>()
    func finish() {
        images.finish()
        strokes.finish()
        texts.finish()
    }

    @MainActor fileprivate func check(text: GraphicsContext.ResolvedText, lines: [(String, CGRect)],
                                      origin: CGPoint, transform: CGAffineTransform, _ trial: () -> Void) {
        func bits(_ value: CGFloat) -> UInt64 { Double(value).bitPattern }
        let placement = [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty,
                         origin.x, origin.y, text.font.pointSize, text.font.ascender].map(bits)
        let key = TextTrial(font: TextFaceKey(font: text.font, face: text.face), placement: placement,
                            lines: lines.map { line, frame in
            TextLine(bytes: Array(line.utf8), frame: [frame.minX, frame.minY].map(bits))
        })
        guard texts.value(for: key) == nil else { return }
        trial()
        texts.keep(true, for: key)
    }

    @MainActor fileprivate func check(image: UIImage, rect: CGRect, transform: CGAffineTransform, _ trial: () -> Void) {
        guard image.nashiHasFixedDrawSource else { return trial() }
        let placement = [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty,
                         rect.origin.x, rect.origin.y, rect.size.width, rect.size.height]
            .map { Double($0).bitPattern }
        let key = ImageKey(identity: ObjectIdentifier(image), placement: placement)
        guard images.value(for: key)?.image !== image else { return }
        trial()
        images.keep(ImageTrial(image: image), for: key)
    }

    fileprivate func check(path: Path, style: StrokeStyle, transform: CGAffineTransform, _ trial: () -> Void) {
        func bits(_ value: CGFloat) -> UInt64 { Double(value).bitPattern }
        // Use the bitmap's actual transform and retain the bits of every geometry input.
        var key = [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty,
                   style.lineWidth, style.miterLimit, style.dashPhase].map(bits)
        key.append(UInt64(truncatingIfNeeded: style.lineCap.rawValue))
        key.append(UInt64(truncatingIfNeeded: style.lineJoin.rawValue))
        key.append(UInt64(style.dash.count))
        key.append(contentsOf: style.dash.map(bits))
        for (command, points) in path.geometryCommands {
            key.append(UInt64(command))
            for point in points {
                key.append(bits(point.x))
                key.append(bits(point.y))
            }
        }
        guard strokes.value(for: key) == nil else { return }
        trial()
        strokes.keep(true, for: key)
    }
}

/// The layer that contexts draw into; copies of a context share it. It keeps what was drawn, in
/// order, and makes no pixel of it.
@usableFromInline internal final class CanvasSurface {
    let geometry: CanvasGeometry
    let trials: CanvasTrials
    let paints: CanvasResolvedPaints
    private(set) var operations: [CanvasOperation] = []
    /// Whether one of the drawings widens a small difference, so that all of them are made exactly.
    private(set) var widens = false
    /// The bytes of pixels, made at their call, that the operations and their clips hold.
    private(set) var held = 0
    /// The bounds, in the canvas' coordinates, of the geometry drawn into the layer.
    private(set) var drawn = CGRect.null
    private(set) var drawnThroughFilter = false
    private(set) var bitmapTrials = 0

    fileprivate func trialBitmap() { bitmapTrials += 1 }

    func countTrials(in child: CanvasSurface) { bitmapTrials += child.bitmapTrials }

    init(size: CGSize, scale: CGFloat, trials: CanvasTrials, paints: CanvasResolvedPaints) {
        geometry = CanvasGeometry(size: size, scale: scale)
        self.trials = trials
        self.paints = paints
    }

    func hold(_ bytes: Int) { held += bytes }

    /// Keeps a drawing until the pixels are read. One that `widens` is a blend or filter that can turn a
    /// difference of a level into many. Where more pixels are held than two layers have, what is kept is
    /// painted into one, so that a list takes no more memory than a few of them.
    @MainActor func record(clip: CanvasClip?, widens: Bool, holding bytes: Int = 0, _ work: CanvasWork) {
        self.widens = self.widens || widens
        operations.append(CanvasOperation(clip: clip, work: work))
        hold(bytes)
        guard held > geometry.width * geometry.height * 8 else { return }
        // A later drawing may widen what is kept.
        let pixels = CanvasBitmap(geometry, painting: operations, exact: true).pixels()
        operations = [CanvasOperation(clip: nil, work: .whole(pixels))]
        held = pixels.data.count * 4
    }

    /// Drops what was recorded, for a layer that is not read.
    func discard() { (operations, held) = ([], 0) }

    /// The image of what has been drawn so far; nil for a layer without pixels.
    @MainActor func picture() -> LazyPicture? {
        let geometry = geometry, operations = operations, exact = widens
        guard geometry.width > 0, geometry.height > 0 else { return nil }
        return LazyPicture(scale: geometry.scale) {
            guard let image = CanvasBitmap(geometry, painting: operations, exact: exact).image() else { nashiUnimplemented("Canvas") }
            return image
        }
    }

    func note(_ bounds: CGRect, filtered: Bool) {
        drawn = drawn.union(bounds)
        if filtered && !bounds.isNull { drawnThroughFilter = true }
    }
}

/// What the drawings that need nothing of the main actor put on the layer, made side by side.
private func prepared(_ batch: ArraySlice<CanvasOperation>, exact: Bool) -> [[CanvasComposite]] {
    var made = [[CanvasComposite]](repeating: [], count: batch.count)
    made.withUnsafeMutableBufferPointer { made in
        nonisolated(unsafe) let results = made
        DispatchQueue.concurrentPerform(iterations: batch.count) { index in
            if case .apart(let prepare) = batch[batch.startIndex + index].work { results[index] = prepare(exact) }
        }
    }
    return made
}

/// The pixels of a layer.
internal final class CanvasBitmap {
    private let width, height: Int
    let pixelBounds: PixelRect
    private let context: CGContext?

    /// The drawings are made ready a few at a time, and laid on the layer in order.
    @MainActor init(_ geometry: CanvasGeometry, painting operations: [CanvasOperation], exact: Bool) {
        (width, height, pixelBounds) = (geometry.width, geometry.height, geometry.pixelBounds)
        context = bitmap(width, height)
        var masks = ClipMasks(operations)
        // The drawings of the normal mode that wait to be laid, and the pixels of their rectangles.
        var waiting: [CanvasComposite] = [], pixels = 0
        func layWaiting() {
            lay(waiting)
            (waiting, pixels) = ([], 0)
        }
        var start = 0
        while start < operations.count {
            let batch = operations[start..<min(start + 64, operations.count)]
            for (operation, ready) in zip(batch, prepared(batch, exact: exact)) {
                var drawings = ready
                switch operation.work {
                case .apart: break
                case .inPlace(let prepare): drawings = prepare(exact)
                case .whole(let painted):
                    layWaiting()
                    if let context { write(painted, to: context) }
                }
                let mask = operation.clip.map { masks.take($0) }
                for drawing in drawings {
                    let drawing = clipped(drawing, to: mask)
                    guard drawing.mode == .normal else {
                        layWaiting()
                        composite(drawing)
                        continue
                    }
                    waiting.append(drawing)
                    pixels += drawing.rect.count
                    // What waits is bounded by the pixels of two layers.
                    if pixels >= 2 * pixelBounds.count { layWaiting() }
                }
            }
            start += batch.count
        }
        layWaiting()
    }

    func image() -> CGImage? { context?.makeImage() }

    func pixels() -> Pixels {
        guard let context else { return Pixels(pixelBounds) }
        return read(context, pixelBounds)
    }

    /// A drawing as far as the mask of the whole layer lets it lie.
    private func clipped(_ drawing: CanvasComposite, to clip: [UInt8]?) -> CanvasComposite {
        guard let clip else { return drawing }
        let rect = drawing.rect
        // The clip over the drawing's rectangle, none of it outside the layer.
        var mask = [UInt8](repeating: 0, count: rect.count)
        let area = rect.intersection(pixelBounds)
        for row in area.y..<area.y + area.height {
            for column in area.x..<area.x + area.width {
                mask[(row - rect.y) * rect.width + column - rect.x] = clip[row * pixelBounds.width + column]
            }
        }
        let weights = drawing.coverage.map { zip(mask, $0).map(product) } ?? mask
        return CanvasComposite(source: drawing.source, rect: rect, coverage: weights, mode: drawing.mode, alpha: drawing.alpha)
    }

    /// Lays drawings of the normal mode: the rows are shared in bands, each of which takes them in order.
    private func lay(_ drawings: [CanvasComposite]) {
        guard let context, !drawings.isEmpty else { return }
        nonisolated(unsafe) let bytes = context.data!
        let stride = context.bytesPerRow, bounds = pixelBounds, rows = 128
        DispatchQueue.concurrentPerform(iterations: (bounds.height + rows - 1) / rows) { index in
            let band = PixelRect(x: 0, y: index * rows, width: bounds.width, height: rows).intersection(bounds)
            for drawing in drawings { drawing.lay(into: bytes, stride: stride, within: band) }
        }
    }

    /// Composites a drawing of another mode, where its coverage says how far.
    private func composite(_ drawing: CanvasComposite) {
        let (source, rect, coverage, mode, alpha) = (drawing.source, drawing.rect, drawing.coverage, drawing.mode, drawing.alpha)
        let area = rect.intersection(pixelBounds)
        guard let context, !area.isEmpty else { return }
        let bytes = context.data!, stride = context.bytesPerRow
        let first = (area.y - rect.y) * rect.width + area.x - rect.x
        guard let layer = bitmap(area.width, area.height) else { return }
        var clipped = Pixels(area)
        for row in 0..<area.height {
            for column in 0..<area.width {
                switch source {
                case .solid(let color): clipped.data[row * area.width + column] = color
                case .each(let pixels): clipped.data[row * area.width + column] = pixels[first + row * rect.width + column]
                }
            }
        }
        write(clipped, to: layer)
        guard let image = layer.makeImage() else { nashiUnimplemented("GraphicsContext") }
        var before: [UInt8] = []
        if coverage != nil {
            before.reserveCapacity(area.count * 4)
            for row in area.y..<area.y + area.height {
                let start = bytes.assumingMemoryBound(to: UInt8.self) + row * stride + area.x * 4
                before.append(contentsOf: UnsafeBufferPointer(start: start, count: area.width * 4))
            }
        }
        context.saveGState()
        context.setBlendMode(mode)
        context.setAlpha(CGFloat(alpha))
        context.draw(image, in: CGRect(x: area.x, y: height - area.y - area.height, width: area.width, height: area.height))
        context.restoreGState()
        guard let coverage else { return }
        let target = bytes.assumingMemoryBound(to: UInt8.self)
        for row in 0..<area.height {
            for column in 0..<area.width {
                let weight = Int(coverage[first + row * rect.width + column])
                if weight == 255 { continue }
                for channel in 0..<4 {
                    let index = (row + area.y) * stride + (column + area.x) * 4 + channel
                    let old = Int(before[(row * area.width + column) * 4 + channel])
                    target[index] = UInt8((old * (255 - weight) + Int(target[index]) * weight + 127) / 255)
                }
            }
        }
    }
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
    /// Set where every pixel is this color as far as it is covered: its alpha says how far.
    var color: UInt32? = nil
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
        var masks = ClipMasks([CanvasOperation(clip: self, work: .apart { _ in [] })])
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

private enum CanvasPaint: Sendable {
    case solid(RGBA)
    /// Stops in order, along the line from `start` to `start + along`, ends held.
    case linear(stops: [(location: Double, color: RGBA)], start: CGPoint, along: CGVector)
    /// The color at a point of user space.
    case varying(@Sendable (CGPoint) -> RGBA)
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

private func premultiplied(_ stops: [(location: Double, color: RGBA)]) -> [(location: Double, color: RGBA)] {
    stops.map { stop in
        var color = stop.color * stop.color.w
        color.w = stop.color.w
        return (stop.location, color)
    }
}

/// The premultiplied color at `t` of premultiplied stops, as `sample` mixes them.
@inline(__always) private func mix(_ stops: UnsafeBufferPointer<(location: Double, color: RGBA)>, at t: Double) -> RGBA {
    let last = stops.count - 1
    if !(t > stops[0].location) { return stops[0].color }
    if t >= stops[last].location { return stops[last].color }
    var low = 0, high = last
    while high - low > 1 {
        let middle = (low + high) / 2
        if stops[middle].location <= t { low = middle } else { high = middle }
    }
    let a = stops[low], b = stops[high]
    let fraction = b.location > a.location ? (t - a.location) / (b.location - a.location) : 1
    return a.color + (b.color - a.color) * fraction
}

/// Sets each covered pixel of a region's words to what `color` gives for its column and row.
@inline(__always) private func fillCovered(_ words: inout [UInt32], _ region: PixelRect, coverage: [UInt8],
                                    _ color: (_ column: Int, _ row: Int) -> UInt32) {
    words.withUnsafeMutableBufferPointer { words in
        coverage.withUnsafeBufferPointer { coverage in
            for row in 0..<region.height {
                for column in 0..<region.width where coverage[row * region.width + column] != 0 {
                    words[row * region.width + column] = color(column, row)
                }
            }
        }
    }
}

private func decoded(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
private func encoded(_ v: Double) -> Double { v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055 }

/// The stops of a shading gradient, their locations in order.
private func shadingStops(_ gradient: Gradient, resolve: (Color) -> RGBA) -> [(location: Double, color: RGBA)] {
    var last = -Double.infinity
    return gradient.stops.map { stop -> (location: Double, color: RGBA) in
        guard stop.location.isFinite else { nashiUnimplemented("Gradient.Stop") }
        last = max(last, Double(stop.location))
        return (last, resolve(stop.color))
    }
}

/// A shading gradient: interpolated between its stops in sRGB, or in linear light.
private func gradientColors(_ given: [(location: Double, color: RGBA)],
                            _ options: GraphicsContext.GradientOptions) -> @Sendable (Double) -> RGBA {
    let linear = options.contains(.linearColor)
    let stops = !linear ? given
        : given.map { ($0.location, RGBA(decoded($0.color.x), decoded($0.color.y), decoded($0.color.z), $0.color.w)) }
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

extension Color {
    /// These colors depend only on the canvas's fixed traits and contain no caller-supplied provider.
    var hasFixedCanvasColor: Bool {
        switch storage {
        case .components, .displayP3, .system: true
        case .faded(let base, _): base.hasFixedCanvasColor
        case .mixed(let first, let second, _, _): first.hasFixedCanvasColor && second.hasFixedCanvasColor
        case .uiColor, .cgColor, .named: false
        }
    }
}

extension GraphicsContext {
    @MainActor private func resolvedColor(_ color: Color) -> RGBA {
        let environment = state.environment
        guard color.hasFixedCanvasColor else { return components(color, environment) }
        if let value = surface.paints.colors.value(for: color) { return value }
        let value = components(color, environment)
        surface.paints.colors.keep(value, for: color)
        return value
    }

    @MainActor private func stops(for gradient: Gradient, options: GradientOptions) -> [(location: Double, color: RGBA)] {
        guard options.rawValue & ~7 == 0 else { nashiUnimplemented("GraphicsContext.GradientOptions") }
        guard gradient.stops.allSatisfy({ $0.color.hasFixedCanvasColor }) else {
            return shadingStops(gradient) { components($0, state.environment) }
        }
        if let stops = surface.paints.gradients.value(for: gradient) { return stops }
        let stops = shadingStops(gradient) { resolvedColor($0) }
        surface.paints.gradients.keep(stops, for: gradient)
        return stops
    }

    @MainActor private func sampler(for gradient: Gradient, options: GradientOptions,
                                    stops: [(location: Double, color: RGBA)]? = nil) -> @Sendable (Double) -> RGBA {
        guard gradient.stops.allSatisfy({ $0.color.hasFixedCanvasColor }) else {
            return gradientColors(stops ?? self.stops(for: gradient, options: options), options)
        }
        let key = CanvasGradientKey(gradient: gradient, options: options.rawValue)
        if let found = surface.paints.samplers.value(for: key) { return found }
        let found = gradientColors(stops ?? self.stops(for: gradient, options: options), options)
        surface.paints.samplers.keep(found, for: key)
        return found
    }

    /// The shading's colors for an object of `bounds`, in user space.
    @MainActor private func paint(_ shading: Shading, bounds: CGRect) -> CanvasPaint {
        let environment = state.environment
        switch shading.source {
        case let .color(color):
            return .solid(resolvedColor(color))
        case let .linear(gradient, start, end, options):
            guard [start.x, start.y, end.x, end.y].allSatisfy(\.isFinite) else {
                nashiUnimplemented("GraphicsContext.Shading.linearGradient(_:startPoint:endPoint:options:)")
            }
            let dx = end.x - start.x, dy = end.y - start.y, length = dx * dx + dy * dy
            let stops = stops(for: gradient, options: options)
            if options.rawValue == 0 && length > 0 && !stops.isEmpty {
                return .linear(stops: stops, start: start, along: CGVector(dx: dx, dy: dy))
            }
            let colors = sampler(for: gradient, options: options, stops: stops)
            return .varying { colors(length > 0 ? Double(((($0.x - start.x) * dx + ($0.y - start.y) * dy) / length)) : 1) }
        case let .radial(gradient, center, start, end, options):
            guard [center.x, center.y, start, end].allSatisfy(\.isFinite), start >= 0, end >= 0 else {
                nashiUnimplemented("GraphicsContext.Shading.radialGradient(_:center:startRadius:endRadius:options:)")
            }
            let colors = sampler(for: gradient, options: options)
            return .varying { colors(start == end ? 1 : Double((hypot($0.x - center.x, $0.y - center.y) - start) / (end - start))) }
        case let .conic(gradient, center, angle, options):
            guard center.x.isFinite, center.y.isFinite, angle.radians.isFinite else {
                nashiUnimplemented("GraphicsContext.Shading.conicGradient(_:center:angle:options:)")
            }
            let colors = sampler(for: gradient, options: options)
            return .varying {
                let turns = (Double(atan2($0.y - center.y, $0.x - center.x)) - angle.radians) / (2 * .pi)
                return colors(turns - turns.rounded(.down))
            }
        case let .style(style):
            return paint(style, bounds: bounds)
        case .foreground:
            if case let .gradient(gradient) = environment.foregroundPaint {
                return paint(gradient, bounds: bounds)
            }
            guard let color = foregroundPaint(environment).color else {
                nashiUnimplemented("GraphicsContext.Shading.style(_:)")
            }
            return .solid(components(Color(color), environment))
        }
    }

    @MainActor private func paint(_ style: any ShapeStyle, bounds: CGRect) -> CanvasPaint {
        let api = "GraphicsContext.Shading.style(_:)"
        let environment = state.environment
        let base = (style as? AnyShapeStyle)?.base ?? style
        if let color = Color(style: base) { return .solid(resolvedColor(color)) }
        if case let .gradient(gradient) = ForegroundPaint.gradient(of: base) {
            return paint(gradient, bounds: bounds)
        }
        if base is TintShapeStyle {
            return .solid(components(Color(environment.foregroundColor(own: .tint)), environment))
        }
        guard let hierarchical = base as? HierarchicalShapeStyle else { nashiUnimplemented(api) }
        // The second level of a color is that color at half its opacity (SwiftUI/Canvas/style_shading_hierarchical).
        if hierarchical.level == 1, case .color(let outer)? = environment.foregroundPaint {
            return .solid(resolvedColor(outer.opacity(0.5)))
        }
        let level = ForegroundPaint.level(hierarchical.level)
        if case let .gradient(gradient) = level.over(environment.foregroundPaint) {
            return paint(gradient, bounds: bounds)
        }
        return .solid(components(Color(environment.foregroundColor(own: level)), environment))
    }

    /// A style gradient's perceptual ramp is independent of its geometry and bounds.
    @MainActor private func paint(_ gradient: GradientPaint, bounds: CGRect) -> CanvasPaint {
        let fixed = gradient.stops.allSatisfy { $0.color.hasFixedCanvasColor }
        let key = Gradient(stops: gradient.stops)
        let stops: [(location: Double, color: RGBA)]
        if fixed, let found = surface.paints.styleRamps.value(for: key) {
            guard !bounds.isNull else { nashiUnimplemented("GraphicsContext.Shading.style(_:)") }
            stops = found
        } else {
            let resolved = ResolvedGradient(gradient, environment: state.environment)
            guard !bounds.isNull else { nashiUnimplemented("GraphicsContext.Shading.style(_:)") }
            let (values, locations) = resolved.ramp()
            stops = locations.indices.map { index in
                (location: Double(locations[index]),
                 color: RGBA(Double(values[index * 4]), Double(values[index * 4 + 1]),
                             Double(values[index * 4 + 2]), Double(values[index * 4 + 3])))
            }
            if fixed { surface.paints.styleRamps.keep(stops, for: key) }
        }
        func point(_ unit: UnitPoint) -> CGPoint {
            CGPoint(x: bounds.minX + unit.x * bounds.width, y: bounds.minY + unit.y * bounds.height)
        }
        switch gradient.geometry {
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
    private func region(of bounds: CGRect, device: CGAffineTransform) -> PixelRect {
        let geometry = surface.geometry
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

    /// Whether what is drawn now can turn a difference of a level in what lies below, or in itself, into many.
    private var widens: Bool {
        state.blendMode != .normal || state.filters.contains {
            switch $0.filter.kind {
            case let .blur(_, opaque): return opaque
            case let .shadow(_, _, _, mode, _): return mode != .normal
            }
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
                let tint = resolvedColor(color)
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
        let part: NashiCostPart
        switch operation {
        case .fill: part = .graphicsFill
        case .stroke: part = .graphicsStroke
        }
        let cost = NashiCostParts.begin(part)
        defer { NashiCostParts.end(cost) }
        guard let edges = path.paintedEdges(operation) else { return }
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        guard device.isInvertible else { return }
        let bounds = CGRect(x: edges.minX, y: edges.minY, width: edges.maxX - edges.minX, height: edges.maxY - edges.minY)
        let area = region(of: bounds, device: device)
        guard !area.isEmpty else { return }
        let pathBounds = path.boundingRect
        var drawn = pathBounds
        switch operation {
        case .fill:
            geometry.checkFill(of: path, coordinateLimit: max(abs(edges.minX), abs(edges.minY), abs(edges.maxX), abs(edges.maxY)),
                               device: device, region: area)
        case .stroke(let style):
            drawn = drawn.insetBy(dx: -style.lineWidth / 2, dy: -style.lineWidth / 2)
            let trial = PixelRect(x: area.x, y: area.y, width: 1, height: 1)
            let transform = geometry.bitmapTransform(device, region: trial).concatenating(.identity)
            surface.trials.check(path: path, style: style, transform: transform) {
                let trialCost = NashiCostParts.begin(.trialStroke)
                defer { NashiCostParts.end(trialCost) }
                surface.trialBitmap()
                _ = geometry.coverage(of: path, operation, device: device, region: trial, exact: true)
            }
        }
        note(drawn)
        let paint = paint(shading, bounds: pathBounds)
        let composition = composition(paintAlpha: paint.alpha, over: area)
        surface.record(clip: state.clip, widens: widens, .apart { exact in
            let deferredCost = NashiCostParts.begin(part, counting: false)
            defer { NashiCostParts.end(deferredCost) }
            let coverage = geometry.coverage(of: path, operation, device: device, region: area, exact: exact)
            return composition.composites(colors(paint, device: device, region: area, coverage: coverage, exact: exact),
                                          of: area, coverage: coverage, exact: exact)
        })
    }

    /// A layer drawn as one object.
    @MainActor internal func draw(_ layer: CanvasSurface) {
        let area = surface.geometry.pixelBounds
        surface.note(layer.drawn.intersection(state.clipBounds),
                     filtered: !state.filters.isEmpty || layer.drawnThroughFilter)
        // A transform without an inverse leaves a layer drawn under it with no area.
        guard !area.isEmpty, state.transform.isInvertible else { return }
        // Without filters the layer lies where its pixels are.
        let grown = state.filters.isEmpty ? area : region(of: surface.geometry.bounds.applying(state.transform.inverted()),
                                                                  device: surface.geometry.device(state.transform))
        guard !grown.isEmpty else { return }
        let composition = composition(paintAlpha: 1, over: grown)
        let geometry = layer.geometry, operations = layer.operations, layerWidens = layer.widens
        surface.record(clip: state.clip, widens: widens, holding: layer.held, .inPlace { exact in
            let cost = NashiCostParts.begin(.graphicsLayer, counting: false)
            defer { NashiCostParts.end(cost) }
            var pixels = CanvasBitmap(geometry, painting: operations, exact: exact || layerWidens).pixels()
            if !composition.filters.isEmpty {
                var padded = Pixels(grown)
                let shared = area.intersection(grown)
                for row in shared.y..<shared.y + shared.height {
                    let from = row * area.width, to = (row - grown.y) * grown.width - grown.x
                    padded.data.replaceSubrange(to..<to + area.width, with: pixels.data[from..<from + area.width])
                }
                pixels = padded
            }
            return composition.composites(.each(pixels.data), of: pixels.rect,
                                          coverage: [UInt8](repeating: 255, count: pixels.rect.count), exact: exact)
        })
    }

    /// Draws `draw`'s user-space drawing of `rect` as it is, or as the mask of a shading. `deferred`,
    /// `draw` runs when the layer is painted, and at the call only for the pixel at the middle, so that
    /// it traps there; it must call no code of the app.
    @MainActor private func drawObject(in rect: CGRect, shading: Shading?, deferred: Bool, image: UIImage,
                                       _ draw: @escaping @MainActor (CGContext) -> Void) {
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        guard [rect.minX, rect.minY, rect.width, rect.height].allSatisfy(\.isFinite) else {
            nashiUnimplemented("GraphicsContext.draw(_:in:style:)")
        }
        guard device.isInvertible else { return }
        note(rect)
        let area = region(of: rect, device: device)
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
            let trial = PixelRect(x: middle.x + 1, y: middle.y + 1, width: 1, height: 1)
            let transform = geometry.bitmapTransform(device, region: trial).concatenating(.identity)
            surface.trials.check(image: image, rect: rect, transform: transform) {
                NashiCostParts.measure(.trialImage) {
                    if let context = geometry.probe(device, region: trial) {
                        surface.trialBitmap()
                        draw(context)
                    }
                }
            }
        }
        let paint = shading.map { self.paint($0, bounds: rect) }
        // The image is drawn into a bitmap of the whole region, of which the call tries one pixel.
        requireDrawable(area, merges: true)
        let composition = composition(paintAlpha: paint?.alpha ?? 1, over: area)
        surface.record(clip: state.clip, widens: widens, holding: (made?.data.count ?? 0) * 4, .inPlace { exact in
            let cost = NashiCostParts.begin(.graphicsImage, counting: false)
            defer { NashiCostParts.end(cost) }
            var pixels = (made ?? object()).data
            let coverage = pixels.map { UInt8(truncatingIfNeeded: $0 >> 24) }
            if let paint {
                return composition.composites(colors(paint, device: device, region: area, coverage: coverage, exact: exact),
                                              of: area, coverage: coverage, exact: exact)
            }
            // The colors apart from the coverage.
            for index in 0..<area.count where coverage[index] > 0 {
                let value = pixels[index], a = value >> 24
                var found: UInt32 = 0
                for shift: UInt32 in [0, 8, 16, 24] { found |= min(255, ((value >> shift & 255) * 255 + a / 2) / a) << shift }
                pixels[index] = found
            }
            return composition.composites(.each(pixels), of: area, coverage: coverage, exact: exact)
        })
    }

    @MainActor internal func drawImage(_ image: ResolvedImage, in rect: CGRect, style: FillStyle) {
        let cost = NashiCostParts.begin(.graphicsImage)
        defer { NashiCostParts.end(cost) }
        guard style.isAntialiased else { nashiUnimplemented("GraphicsContext.draw(_:in:style:)") }
        let source = image.image
        let dark = state.environment.colorScheme == .dark
        // An app's subclass draws by its own code, and an animated or capped image may trap.
        let plain = type(of: source) == UIImage.self && source.images == nil && source.capInsets == .zero
        drawObject(in: rect, shading: image.shading, deferred: plain, image: source) { context in
            UIGraphicsPushContext(context)
            defer { UIGraphicsPopContext() }
            UITraitCollection(userInterfaceStyle: dark ? .dark : .light).performAsCurrent {
                source.draw(in: rect)
            }
        }
    }

    @MainActor internal func drawText(_ text: ResolvedText, in rect: CGRect) {
        let cost = NashiCostParts.begin(.graphicsText)
        defer { NashiCostParts.end(cost) }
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
        let area = region(of: bounds, device: device)
        guard !area.isEmpty else { return }
        let (font, face) = (text.font, text.face)
        let fill: @MainActor (CGContext) -> Void = { context in
            context.setFillColor(CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [1, 1, 1, 1])!)
            Text.fillGlyphs(lines, font: font, face: face, origin: rect.origin, downward: true, in: context)
        }
        // A character without a glyph, or an outline Core Graphics refuses, traps here.
        let trial = PixelRect(x: area.x, y: area.y, width: 1, height: 1)
        let transform = geometry.bitmapTransform(device, region: trial).concatenating(.identity)
        surface.trials.check(text: text, lines: lines, origin: rect.origin, transform: transform) {
            NashiCostParts.measure(.trialText) {
                if let context = geometry.probe(device, region: trial) {
                    surface.trialBitmap()
                    fill(context)
                }
            }
        }
        let paint = paint(shading, bounds: rect)
        let composition = composition(paintAlpha: paint.alpha, over: area)
        surface.record(clip: state.clip, widens: widens, .inPlace { exact in
            let deferredCost = NashiCostParts.begin(.graphicsText, counting: false)
            defer { NashiCostParts.end(deferredCost) }
            guard let context = geometry.drawingContext(device, region: area) else { return [] }
            fill(context)
            let coverage = alphas(context, area)
            return composition.composites(colors(paint, device: device, region: area, coverage: coverage, exact: exact),
                                          of: area, coverage: coverage, exact: exact)
        })
    }
}

extension CanvasPaint {
    /// Its alpha where it is one color.
    fileprivate var alpha: Double {
        if case .solid(let color) = self { return color.w }
        return 1
    }
}

/// The paint's premultiplied colors over a region, at least where `coverage` is not zero.
private func colors(_ paint: CanvasPaint, device: CGAffineTransform, region: PixelRect,
                    coverage: [UInt8], exact: Bool) -> NashiPixelSource {
    func word(_ color: RGBA) -> UInt32 {
        let c = color.clamped(lowerBound: .zero, upperBound: .one)
        var scaled = c * c.w
        scaled.w = c.w
        return nashiPixel(scaled * 255)
    }
    switch paint {
    case .solid(let color):
        return .solid(word(color))
    case let .linear(stops, start, along) where exact:
        let length = along.dx * along.dx + along.dy * along.dy
        return colors(.varying { sample(stops, at: Double((($0.x - start.x) * along.dx + ($0.y - start.y) * along.dy) / length)) },
                      device: device, region: region, coverage: coverage, exact: true)
    case let .linear(stops, start, along):
        let inverse = device.inverted()
        let length = Double(along.dx * along.dx + along.dy * along.dy)
        // From each pixel's own center: stepping from one to the next would miss a hard stop by an ulp.
        func position(_ column: Int, _ row: Int) -> Double {
            let pixel = CGPoint(x: CGFloat(region.x + column) + 0.5, y: CGFloat(region.y + row) + 0.5).applying(inverse)
            return Double((pixel.x - start.x) * along.dx + (pixel.y - start.y) * along.dy) / length
        }
        var result = [UInt32](repeating: 0, count: region.count)
        let mixed = premultiplied(stops)
        // Two stops apart are one segment, which needs no search.
        if stops.count == 2 && stops[1].location > stops[0].location {
            let from = stops[0].location, span = stops[1].location - from
            let first = SIMD4<Float>(mixed[0].color * 255), rest = SIMD4<Float>(mixed[1].color * 255) - first
            fillCovered(&result, region, coverage: coverage) { column, row in
                nashiPixel(first + rest * Float(min(1, max(0, (position(column, row) - from) / span))))
            }
        } else {
            mixed.withUnsafeBufferPointer { stops in
                fillCovered(&result, region, coverage: coverage) { column, row in
                    nashiPixel(mix(stops, at: position(column, row)) * 255)
                }
            }
        }
        return .each(result)
    case .varying(let color):
        let inverse = device.inverted()
        var result = [UInt32](repeating: 0, count: region.count)
        for row in 0..<region.height {
            let y = CGFloat(region.y + row) + 0.5
            for column in 0..<region.width where coverage[row * region.width + column] != 0 {
                let pixel = CGPoint(x: CGFloat(region.x + column) + 0.5, y: y)
                result[row * region.width + column] = word(color(pixel.applying(inverse)))
            }
        }
        return .each(result)
    }
}

/// A filter with what it takes from the context it was added to and drawn with.
private enum PreparedFilter {
    case blur((x: Double, y: Double), opaque: Bool)
    case shadow(RGBA, (x: Double, y: Double), moved: (x: Int, y: Int), mode: CGBlendMode, options: GraphicsContext.ShadowOptions)

    /// All of a filter that its result over a drawing follows from.
    var parameters: [Double] {
        switch self {
        case let .blur(sigma, opaque):
            return [0, sigma.x, sigma.y, opaque ? 1 : 0]
        case let .shadow(tint, sigma, moved, mode, options):
            return [1, sigma.x, sigma.y, Double(moved.x), Double(moved.y), tint.x, tint.y, tint.z, tint.w,
                    Double(mode.rawValue), Double(options.rawValue)]
        }
    }
}

/// How one drawing is put on its layer, as the context was when it drew.
private struct Composition: @unchecked Sendable {
    let filters: [PreparedFilter]
    let apart: Bool
    let mode: CGBlendMode
    let opacity: Double
    let paintAlpha: Double

    /// What covers `coverage` of a region in the paint's colors there, through filters, opacity and the
    /// blend mode.
    func composites(_ paint: NashiPixelSource, of rect: PixelRect, coverage: [UInt8], exact: Bool) -> [CanvasComposite] {
        guard !rect.isEmpty else { return [] }
        if filters.isEmpty {
            return [CanvasComposite(source: paint, rect: rect, coverage: coverage, mode: mode, alpha: opacity)]
        }
        var color: UInt32?
        if case .solid(let value) = paint { color = value }
        let drawn = nashiCovered(paint, by: coverage)
        // A shape that was filtered before, and is the same shape filtered the same way, is taken again.
        let key = CanvasKept.Key(pixels: drawn, width: rect.width, color: color, paintAlpha: paintAlpha, exact: exact,
                                 filters: filters.map(\.parameters))
        let layers = CanvasKept.shared.layers(for: key) {
            var layers = [FilteredLayer(pixels: Pixels(rect, drawn), mode: .normal, color: color)]
            for filter in filters { layers = apply(filter, to: layers, exact: exact) }
            return apart ? layers.map(\.pixels.data) : [merged(layers).data]
        }
        return layers.map { CanvasComposite(source: .each($0), rect: rect, coverage: nil, mode: mode, alpha: opacity) }
    }

    /// The layers that filtered layers of one object become, bottom first. A blur takes each by itself,
    /// a shadow takes them as one object.
    private func apply(_ filter: PreparedFilter, to layers: [FilteredLayer], exact: Bool) -> [FilteredLayer] {
        switch filter {
        case let .blur(sigma, opaque):
            return layers.map { layer in
                if let color = layer.color, !exact, !opaque, color >> 24 > 0 {
                    return FilteredLayer(pixels: blur(layer.pixels, of: color, sigma), mode: layer.mode, color: color)
                }
                return FilteredLayer(pixels: blur(layer.pixels, sigma, opaque), mode: layer.mode)
            }
        case let .shadow(tint, sigma, moved, mode, options):
            let object = FilteredLayer(pixels: layers.count == 1 ? layers[0].pixels : merged(layers), mode: .normal)
            let shadow = FilteredLayer(pixels: shadow(of: object.pixels, tint, sigma, moved, options), mode: mode)
            if options.contains(.shadowOnly) { return [shadow] }
            return options.contains(.shadowAbove) ? [object, shadow] : [shadow, object]
        }
    }

    /// The blur of one color's cover: only the alpha is blurred, and the color follows it.
    private func blur(_ source: Pixels, of color: UInt32, _ sigma: (x: Double, y: Double)) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        let alphas = blurred(source.data.map { Float($0 >> 24) }, width, height, sigma: sigma)
        let channels = SIMD4<Float>(Float(color & 255), Float(color >> 8 & 255), Float(color >> 16 & 255), Float(color >> 24))
            / Float(color >> 24)
        return Pixels(source.rect, alphas.map { nashiPixel(channels * $0) })
    }

    private func blur(_ source: Pixels, _ sigma: (x: Double, y: Double), _ opaque: Bool) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        let samples = source.data.map { value in
            SIMD4<Float>(SIMD4<UInt8>(UInt8(truncatingIfNeeded: value), UInt8(truncatingIfNeeded: value >> 8),
                                      UInt8(truncatingIfNeeded: value >> 16), UInt8(truncatingIfNeeded: value >> 24)))
        }
        let result = blurred(samples, width, height, sigma: sigma).map { sample -> UInt32 in
            var value = nashiPixel(sample)
            let a = value >> 24
            if opaque && a > 0 {
                for shift: UInt32 in [0, 8, 16] {
                    let channel = min(255, ((value >> shift & 255) * 255 + a / 2) / a)
                    value = value & ~(255 << shift) | channel << shift
                }
                value |= 0xFF00_0000
            }
            return value
        }
        return Pixels(source.rect, result)
    }

    private func shadow(of source: Pixels, _ tint: RGBA, _ sigma: (x: Double, y: Double), _ moved: (x: Int, y: Int),
                        _ options: GraphicsContext.ShadowOptions) -> Pixels {
        let (width, height) = (source.rect.width, source.rect.height)
        var mask = source.data.map { Float($0 >> 24) }
        if options.contains(.invertsAlpha) {
            let full = Float(paintAlpha * 255)
            mask = mask.map { max(0, full - $0) }
        }
        mask = blurred(mask, width, height, sigma: sigma)
        let channels = SIMD4<Double>(tint.x, tint.y, tint.z, 1)
        var shadow = Pixels(source.rect)
        shadow.data.withUnsafeMutableBufferPointer { shadow in
            mask.withUnsafeBufferPointer { mask in
                // Where the mask stays the same, so does the shadow's color.
                var last: (Float, UInt32) = (0, 0)
                for row in 0..<height {
                    // Beyond the region the mask goes on as at its edge.
                    let from = min(height - 1, max(0, row - moved.y)) * width
                    for column in 0..<width {
                        let value = mask[from + min(width - 1, max(0, column - moved.x))]
                        if value != last.0 { last = (value, nashiPixel(channels * (Double(value) * tint.w))) }
                        shadow[row * width + column] = last.1
                    }
                }
            }
        }
        return shadow
    }

    /// Layers of one rectangle composited onto a transparent one, in order.
    private func merged(_ layers: [FilteredLayer]) -> Pixels {
        let rect = layers[0].pixels.rect
        if layers.allSatisfy({ $0.mode == .normal }) && !rect.isEmpty {
            var result = Pixels(rect)
            result.data.withUnsafeMutableBytes { target in
                for layer in layers {
                    nashiCompositeRows(.each(layer.pixels.data), sourceStride: rect.width, sourceStart: 0, weights: nil,
                                    faded: nil, into: target.baseAddress!, stride: rect.width * 4,
                                    width: rect.width, height: rect.height)
                }
            }
            return result
        }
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
