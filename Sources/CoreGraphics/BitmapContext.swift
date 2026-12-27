// SPDX-License-Identifier: Apache-2.0

// API declarations from docs/spec/CoreGraphics/BitmapContext.md.
internal import NashiRuntime
internal import CNashiPixman
import Glibc
internal import FoundationEssentials

fileprivate struct UnboundedRectangle {
    var rect: CGRect
    var transform: CGAffineTransform
    var first: CGPoint
    var second: CGPoint
    var farPoint: CGPoint

    func applying(_ transform: CGAffineTransform) -> UnboundedRectangle {
        UnboundedRectangle(rect: rect, transform: self.transform.concatenating(transform),
                           first: first.applying(transform), second: second.applying(transform),
                           farPoint: farPoint.applying(transform))
    }
}

public final class CGContext: Hashable {
    // Set on the bitmap that becomes a picture of the screen (CALayer.nashiScreenCornerCut).
    package var nashiPicturesScreen = false
    package internal(set) var imageWeightComputations = 0
    package internal(set) var imageComponentConversions = 0

    struct Paint {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 1
        // Set while the current color space is a pattern space.
        var patternSpace: CGColorSpace?
        var pattern: CGPattern?
    }

    struct State {
        var shouldAntialias = true
        var transform = CGAffineTransform.identity
        var fill = Paint()
        var stroke = Paint()
        var lineWidth: CGFloat = 1
        var lineCap = CGLineCap.butt
        var lineJoin = CGLineJoin.miter
        var miterLimit: CGFloat = 10
        var dashLengths: [CGFloat] = []
        var dashPhase: CGFloat = 0
        var alpha: CGFloat = 1
        var blend = CGBlendMode.normal
        var clip: [UInt8]?
        var clipBounds: CGRect?
        var imageClip: ImageClip?
        // ImageDrawing U3: the value is kept in a signed byte.
        var interpolationQuality: Int8 = 0
        var patternPhase = CGSize.zero
        var shadow: Shadow?
        var textDrawingMode = CGTextDrawingMode.fill
        var fontSize: CGFloat = 0
    }

    struct TransparencyLayer {
        let storage: UnsafeMutableRawPointer
        // The layer rectangle's coverage, which also bounds the group composite.
        var mask: [UInt8]?
    }

    var state = State()
    // Not part of the graphics state: restoreGState leaves it (CoreText/LineDrawing U3).
    public var textMatrix = CGAffineTransform.identity
    private var allowsAntialiasing = true
    var antialias: Bool { state.shouldAntialias && allowsAntialiasing }
    private(set) var currentPath = PathCore()
    private var pathBounds = CGRect.null
    private var unboundedPathRectangles: [UnboundedRectangle] = []
    var hasUnboundedPathRectangles: Bool { !unboundedPathRectangles.isEmpty }
    private var stack: [State] = []
    var layers: [TransparencyLayer] = []
    // The default user space, where the pattern matrix maps to.
    var patternBase = CGAffineTransform.identity
    private var storage: UnsafeMutableRawPointer
    private var ownsStorage: Bool
    let pixelWidth: Int
    let pixelHeight: Int
    private(set) var storedBitsPerComponent: Int
    private(set) var storedBitsPerPixel: Int
    private var storedBytesPerRow: Int
    private(set) var storedColorSpace: CGColorSpace?
    private var storedBitmapInfo: CGBitmapInfo
    private(set) var storedAlphaInfo: CGImageAlphaInfo
    // A renderer context that picks its image format from what is drawn
    // (UIGraphicsImageRenderer memo U30). It reports no bitmap.
    private(set) var deferred = false
    var painted = false
    // UIKit or a layer made the context and gave it its flip and scale.
    package var hasOwnedBaseSpace = false
    // The context a view draws in reports no size (UIKit/DrawRect Q22).
    private var hidesSize = false
    // A layer's context draws as a bitmap context does and reports no bitmap (LayersAndConsumers U3).
    private var backsLayer = false
    // The context of a layer made in a view's drawing has the view's scale, which its transforms
    // leave out, and clips a fill to the fill's own bounds (LayersAndConsumers U3, U8).
    private var pixelsPerPoint: CGFloat = 1
    private var isViewLayer = false
    // The view's scale, of the context that a view or its layer draws in.
    package var nashiViewScale: CGFloat?
    private var reportsNoBitmap: Bool { deferred || backsLayer }
    fileprivate func beginViewDrawing() {
        hidesSize = true
        nashiViewScale = state.transform.a
        painted = false
    }
    fileprivate var drewSinceViewDrawingBegan: Bool { painted }
    public var width: Int { reportsNoBitmap || hidesSize ? 0 : pixelWidth }
    public var height: Int { reportsNoBitmap || hidesSize ? 0 : pixelHeight }
    public var bitsPerComponent: Int { reportsNoBitmap ? 0 : storedBitsPerComponent }
    public var bitsPerPixel: Int { reportsNoBitmap || hidesSize ? 0 : storedBitsPerPixel }
    public var bytesPerRow: Int { reportsNoBitmap ? 0 : storedBytesPerRow }
    /// The context was made without a color space; `storedColorSpace` is what it draws in.
    var spaceless = false
    public var colorSpace: CGColorSpace? { reportsNoBitmap || spaceless ? nil : storedColorSpace }
    public var bitmapInfo: CGBitmapInfo { reportsNoBitmap ? [] : storedBitmapInfo }
    public var alphaInfo: CGImageAlphaInfo { reportsNoBitmap ? .none : storedAlphaInfo }
    public init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                 bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace,
                 bitmapInfo: UInt32) {
        let alpha = CGImageAlphaInfo(rawValue: bitmapInfo & 31)!
        let order = bitmapInfo & ~UInt32(31)
        guard width > 0, height > 0 else { return nil }
        if bitsPerComponent == 5, space == CGColorSpaceCreateDeviceRGB(),
           alpha == .premultipliedLast, order == 0 { return nil }
        let rgb = space == CGColorSpaceCreateDeviceRGB() || space.rasterSpaceName == CGColorSpace.sRGB
            || space.rasterSpaceName == CGColorSpace.displayP3
        let gray = space == CGColorSpaceCreateDeviceGray()
        let float = Self.isFloatFormat(bitsPerComponent: bitsPerComponent, space: space, bitmapInfo: bitmapInfo)
        guard float || bitsPerComponent == 8 && (rgb || gray) && alpha.rawValue <= 7
                && [UInt32(0), 4096, 8192, 12288, 16384].contains(order) else {
            nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)")
        }
        let rgbFormat = rgb && [UInt32(1), 2, 5, 6].contains(alpha.rawValue)
            && (order == 0 || order == 8192 || order == CGBitmapInfo.byteOrder32Big.rawValue)
        let grayFormat = gray && [UInt32(0), 1, 5, 7].contains(alpha.rawValue) && order == 0
        guard rgbFormat || grayFormat || float, data == nil || bytesPerRow != 0 else { return nil }
        let pixelBytes = float ? 16 : rgb ? 4 : (alpha.rawValue == 0 || alpha.rawValue == 7 ? 1 : 2)
        let (minimum, overflow) = width.multipliedReportingOverflow(by: pixelBytes)
        guard !overflow, minimum <= Int.max - 31 else { return nil }
        let stride = bytesPerRow == 0 && data == nil ? (minimum + 31) & ~31 : bytesPerRow
        guard stride >= minimum, stride % pixelBytes == 0 else { return nil }
        let (size, sizeOverflow) = stride.multipliedReportingOverflow(by: height)
        guard !sizeOverflow, let memory = data ?? calloc(1, size) else { return nil }
        storage = memory
        ownsStorage = data == nil
        pixelWidth = width
        pixelHeight = height
        storedBitsPerComponent = bitsPerComponent
        storedBitsPerPixel = pixelBytes * 8
        storedBytesPerRow = stride
        storedColorSpace = space
        storedBitmapInfo = CGBitmapInfo(rawValue: bitmapInfo)
        storedAlphaInfo = alpha
    }

    // The bitmap formats of UIKit's image renderer (UIGraphicsImageRenderer
    // memo U13 and U30).
    package enum RendererRange { case standard, extended, deferred }

    package static func nashiRendererContext(width: Int, height: Int, opaque: Bool,
                                             range: RendererRange) -> CGContext? {
        let alpha: CGImageAlphaInfo = range == .standard
            ? (opaque ? .noneSkipFirst : .premultipliedFirst)
            : (opaque ? .noneSkipLast : .premultipliedLast)
        let order = range == .standard ? CGBitmapInfo.byteOrder32Little.rawValue : 0
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: alpha.rawValue | order) else { return nil }
        context.hasOwnedBaseSpace = true
        context.deferred = range == .deferred
        if range == .extended { context.widen() }
        return context
    }

    // Replaces an 8-bit premultiplied RGBA bitmap with half-float extended sRGB.
    private func widen() {
        let (row, overflow) = pixelWidth.multipliedReportingOverflow(by: 8)
        guard layers.isEmpty, !overflow, row <= Int.max - 31,
              let buffer = calloc(pixelHeight, (row + 31) & ~31) else {
            nashiUnimplemented("CGContext extended-range bitmap")
        }
        let stride = (row + 31) & ~31
        for y in 0..<pixelHeight {
            let source = storage.advanced(by: y * storedBytesPerRow).assumingMemoryBound(to: UInt8.self)
            let target = buffer.advanced(by: y * stride).assumingMemoryBound(to: Float16.self)
            for index in 0..<pixelWidth * 4 { target[index] = Float16(source[index]) / 255 }
        }
        free(storage)
        storage = buffer
        storedBitsPerComponent = 16
        storedBitsPerPixel = 64
        storedBytesPerRow = stride
        storedColorSpace = CGColorSpace(name: CGColorSpace.extendedSRGB)
        storedBitmapInfo = CGBitmapInfo(rawValue: storedAlphaInfo.rawValue
            | CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder16Little.rawValue)
    }

    // The context of a layer made from this one: in the drawing of a view or of its layer with the
    // view's scale, and otherwise with one pixel for each point, whatever the scale of this context.
    func layerContext(width: Int, height: Int) -> CGContext? {
        let scale = nashiViewScale ?? 1
        let pixelsWide = CGFloat(width) * scale, pixelsHigh = CGFloat(height) * scale
        // A layer made from a view's CGLayer, a scale below one, and sides that the scale does not take to
        // whole pixels are not observed.
        guard !isViewLayer, scale >= 1,
              pixelsWide == pixelsWide.rounded(), pixelsHigh == pixelsHigh.rounded(),
              storedBitsPerComponent == 8, let space = storedColorSpace else {
            nashiUnimplemented("CGLayer.init(_:size:auxiliaryInfo:)")
        }
        let alpha = storedAlphaInfo == .alphaOnly ? CGImageAlphaInfo.alphaOnly : .premultipliedLast
        guard let wide = Int(exactly: pixelsWide), let high = Int(exactly: pixelsHigh),
              let context = CGContext(data: nil, width: wide, height: high, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space, bitmapInfo: alpha.rawValue) else { return nil }
        context.backsLayer = true
        context.spaceless = spaceless
        if nashiViewScale != nil {
            context.isViewLayer = true
            context.pixelsPerPoint = scale
            context.state.transform = CGAffineTransform(scaleX: scale, y: scale)
            context.patternBase = context.state.transform
            context.hasOwnedBaseSpace = true
        }
        return context
    }

    // Whether fill colors keep components outside the unit range.
    private var keepsExtendedColors: Bool { deferred || storedBitsPerComponent > 8 }

    deinit {
        for layer in layers { free(layer.storage) }
        if ownsStorage { free(storage) }
    }

    var drawingStorage: UnsafeMutableRawPointer { layers.last?.storage ?? storage }
    var drawingStride: Int { layers.isEmpty ? storedBytesPerRow : pixelWidth * 4 }
    var drawingPixelBytes: Int { layers.isEmpty ? storedBitsPerPixel / 8 : 4 }
    var drawingAlphaInfo: CGImageAlphaInfo { layers.isEmpty ? storedAlphaInfo : .premultipliedLast }
    var drawingLittleEndian: Bool { layers.isEmpty && storedBitmapInfo.rawValue & ~UInt32(31) == 8192 }

    public static func == (lhs: CGContext, rhs: CGContext) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    public var data: UnsafeMutableRawPointer? { backsLayer ? nil : storage }
    var deviceTransform: CGAffineTransform { state.transform }
    // User space to the bitmap's pixels up to its flip, for what draws into a context from above.
    package var nashiDeviceTransform: CGAffineTransform { state.transform }
    public var ctm: CGAffineTransform {
        pixelsPerPoint == 1 ? state.transform
            : state.transform.concatenating(CGAffineTransform(scaleX: 1 / pixelsPerPoint, y: 1 / pixelsPerPoint))
    }
    // The device space of a bitmap has its origin at the top left (memo U11, U13
    // and U30 of UIGraphicsImageRenderer).
    public var userSpaceToDeviceSpaceTransform: CGAffineTransform {
        // A view's layer reports no flip.
        if isViewLayer { return ctm }
        return deferred ? deviceTransform : deviceTransform.concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0,
                                                             ty: CGFloat(pixelHeight)))
    }
    private var deviceBounds: CGRect { CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight) }
    public var boundingBoxOfClipPath: CGRect {
        let bounds = state.clipBounds ?? deviceBounds
        return transformDeterminant == 0 ? bounds : bounds.applying(deviceTransform.inverted())
    }
    public var isPathEmpty: Bool { currentPath.elements.isEmpty }
    public var path: CGPath? {
        guard !isPathEmpty else { return nil }
        guard validTransform else { nashiUnimplemented("CGContext.path") }
        let result = CGPath()
        let inverse = deviceTransform.inverted()
        result.core = deviceTransform == .identity ? currentPath : currentPath.applying(inverse)
        result.unboundedRectangles = deviceTransform == .identity ? unboundedPathRectangles :
            unboundedPathRectangles.map { $0.applying(inverse) }
        result.boundPoints = result.core.finiteContours.elements.flatMap(\.points)
        return result
    }

    static func clamp(_ value: CGFloat) -> CGFloat {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    public func setFillColor(_ color: CGColor) {
        replaceFill(paint(color, api: "CGContext.setFillColor(_:)"))
    }
    public func setFillColor(gray: CGFloat, alpha: CGFloat) {
        replaceFill(paint(gray: gray, alpha: alpha))
    }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        replaceFill(paint(red: red, green: green, blue: blue, alpha: alpha,
                          api: "CGContext.setFillColor(red:green:blue:alpha:)"))
    }
    // A deferred or half-float bitmap keeps components outside the unit range.
    func paint(_ color: CGColor, api: String) -> Paint {
        if color.colorSpace?.model == .pattern { return patternPaint(color, api: api) }
        let space = keepsExtendedColors ? CGColorSpace(name: CGColorSpace.extendedSRGB) : storedColorSpace
        guard let destination = space,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let components = converted.components else {
            nashiUnimplemented(api)
        }
        if destination.model == .monochrome { return paint(gray: components[0], alpha: converted.alpha) }
        let kept = keepsExtendedColors && components.allSatisfy { $0.isFinite }
        if !kept && destination.rasterSpaceName != CGColorSpace.displayP3 {
            return paint(red: components[0], green: components[1], blue: components[2],
                         alpha: converted.alpha, api: api)
        }
        let rgb = components.prefix(3).map { kept ? $0 : Self.clamp($0) }
        return Paint(red: rgb[0], green: rgb[1], blue: rgb[2], alpha: Self.clamp(converted.alpha))
    }
    func paint(gray: CGFloat, alpha: CGFloat) -> Paint {
        let component = Self.clamp(gray)
        return Paint(red: component, green: component, blue: component, alpha: Self.clamp(alpha))
    }
    // Device RGB components; their conversion into a Display P3 bitmap is not observed.
    func paint(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, api: String) -> Paint {
        guard storedColorSpace?.rasterSpaceName != CGColorSpace.displayP3 else { nashiUnimplemented(api) }
        var result = Paint(red: Self.clamp(red), green: Self.clamp(green), blue: Self.clamp(blue),
                           alpha: Self.clamp(alpha))
        if let space = storedColorSpace, space.model == .monochrome {
            let color = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(),
                                components: [result.red, result.green, result.blue, 1])!
            let gray = color.converted(to: space, intent: .defaultIntent, options: nil)!.components![0]
            result.red = Self.clamp(gray)
            result.green = result.red
            result.blue = result.red
        }
        return result
    }
    // The fill color as the bitmap keeps it.
    package var nashiFillColor: CGColor {
        let fill = state.fill
        guard let space = keepsExtendedColors ? CGColorSpace(name: CGColorSpace.extendedSRGB) : storedColorSpace,
              let color = CGColor(colorSpace: space, components: space.model == .monochrome
                  ? [fill.red, fill.alpha] : [fill.red, fill.green, fill.blue, fill.alpha]) else {
            nashiUnimplemented("CGContext.fillColor")
        }
        return color
    }
    public func setShouldAntialias(_ shouldAntialias: Bool) { state.shouldAntialias = shouldAntialias }
    public func setAllowsAntialiasing(_ allowsAntialiasing: Bool) { self.allowsAntialiasing = allowsAntialiasing }
    public func setAlpha(_ alpha: CGFloat) { state.alpha = Self.clamp(alpha) }
    public func setBlendMode(_ mode: CGBlendMode) { state.blend = mode }
    public func fill(_ rect: CGRect) { fill([rect]) }
    public func fill(_ rects: [CGRect]) { drawRectangles(rects, clear: false) }
    public func clear(_ rect: CGRect) { drawRectangles([rect], clear: true) }

    var finiteTransform: Bool {
        [deviceTransform.a, deviceTransform.b, deviceTransform.c, deviceTransform.d, deviceTransform.tx, deviceTransform.ty].allSatisfy { $0.isFinite }
    }
    private var transformDeterminant: CGFloat { (-deviceTransform.b * deviceTransform.c).addingProduct(deviceTransform.a, deviceTransform.d) }
    var validTransform: Bool {
        finiteTransform && transformDeterminant.isFinite && transformDeterminant != 0
    }

    func rectangles(_ rects: [CGRect], clippedToViewport: Bool = true) -> PathCore {
        guard clippedToViewport ? validTransform : finiteTransform else { return PathCore() }
        let viewport = validTransform ? castingBounds.applying(deviceTransform.inverted()) : castingBounds
        var result = PathCore()
        for rect in rects {
            if rect.isInfinite && validTransform { return PathCore.rectangle(castingBounds) }
            guard rect.origin.x.isFinite, rect.origin.y.isFinite,
                  !rect.size.width.isNaN, !rect.size.height.isNaN,
                  rect.size.width != -.infinity, rect.size.height != -.infinity else { continue }
            // Infinite extents need a finite outline for rasterization. Finite
            // input geometry is retained for the clip's reported bounds.
            var rectangle = rect
            if !clippedToViewport {
                if !rectangle.size.width.isFinite { rectangle.size.height = 0 }
                else if !rectangle.size.height.isFinite { rectangle.size.width = 0 }
            }
            let visible = clippedToViewport || !rectangle.size.width.isFinite || !rectangle.size.height.isFinite
                ? rectangle.intersection(viewport) : rectangle
            guard !visible.isNull, !clippedToViewport || !visible.isEmpty else { continue }
            result.elements += PathCore.rectangle(visible).applying(deviceTransform).elements
        }
        return result
    }

    private func drawRectangles(_ rects: [CGRect], clear: Bool) {
        beginPath()
        draw(rectangles(rects), rule: .winding, clear: clear, pathFill: false)
    }

    var blendOperation: BlendOperation { BlendOperation(blendModeRawValue: state.blend.rawValue) }

    // The RGBA channel that each byte of a drawing destination's pixel stores.
    var drawingChannels: [Int] {
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let order = first ? [3, 0, 1, 2] : [0, 1, 2, 3]
        if drawingPixelBytes == 4 { return drawingLittleEndian ? Array(order.reversed()) : order }
        if drawingAlphaInfo.rawValue == 7 { return [3] }
        return drawingPixelBytes == 2 ? [0, 3] : [0]
    }

    // A gray bitmap with an alpha byte, skipped or not, and its layers have their
    // own result under the nonseparable modes.
    func composesGrayAlpha(_ mode: BlendOperation) -> Bool { mode.isNonseparable && storedBitsPerPixel == 16 }

    // A gray bitmap and its layers composite in their own byte arithmetic.
    var drawsGray: Bool {
        !spaceless && storedAlphaInfo != .alphaOnly && storedColorSpace?.model == .monochrome
            && storedBitsPerComponent == 8
    }

    var drawingSkipsAlpha: Bool { drawingAlphaInfo == .noneSkipLast || drawingAlphaInfo == .noneSkipFirst }

    // The destination pixel at `offset` as premultiplied RGBA, and its store.
    // `skippedByte` is given for a bitmap that skips its alpha byte: the colors
    // composite over an opaque pixel, and it tells whether the alpha composites
    // over the stored byte.
    func composite(at offset: Int, channels: [Int], skippedByte: Bool? = nil,
                           _ body: (BlendPixel) -> BlendPixel) {
        let bytes = drawingStorage.advanced(by: offset).assumingMemoryBound(to: UInt8.self)
        // A bitmap that stores no alpha is opaque.
        var destination = BlendPixel(0, 0, 0, 1)
        for (index, channel) in channels.enumerated() { destination[channel] = Double(bytes[index]) / 255 }
        if drawingPixelBytes != 4 {
            destination.y = destination.x
            destination.z = destination.x
        }
        var opaque = destination
        if skippedByte != nil { opaque.w = 1 }
        var result = body(opaque)
        if skippedByte == true { result.w = body(destination).w }
        for (index, channel) in channels.enumerated() {
            bytes[index] = UInt8(clamping: Int((result[channel] * 255).rounded()))
        }
    }

    // Hierarchy rendering composites colours before rounding to the output byte.
    fileprivate var nashiHierarchyCompositing = false

    private func compositeHierarchyFill(_ coverage: [UInt8], paint: Paint) {
        let alpha = CGFloat(Float16(paint.alpha)) * state.alpha
        let premultiplied = [paint.red, paint.green, paint.blue].map { CGFloat(Float16(Float16($0) * Float16(alpha))) }
        let bytes = drawingStorage.assumingMemoryBound(to: UInt8.self)
        for y in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let index = y * pixelWidth + x
                // Uncovered pixels cost no floating-point work, and bytes convert through `Int`:
                // the generic conversion from `UInt8` is far slower in an unoptimized build.
                guard coverage[index] != 0 else { continue }
                let covered = Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)
                guard covered != 0 else { continue }
                let amount = CGFloat(Int(covered)) / 255
                let sourceAlpha = alpha * amount
                let offset = y * drawingStride + x * 4
                for channel in 0..<3 {
                    let byte = offset + (drawingLittleEndian ? 2 - channel : channel)
                    let value = premultiplied[channel] * amount * 255 + CGFloat(Int(bytes[byte])) * (1 - sourceAlpha)
                    bytes[byte] = UInt8(clamping: Int(value.rounded()))
                }
                let value = sourceAlpha * 255 + CGFloat(Int(bytes[offset + 3])) * (1 - sourceAlpha)
                bytes[offset + 3] = UInt8(clamping: Int(value.rounded()))
            }
        }
    }

    private func compositeFloat<Component: BinaryFloatingPoint>(_: Component.Type, _ coverage: [UInt8],
                                                               paint: Paint, clear: Bool) {
        let alpha = clear ? 0 : paint.alpha * state.alpha
        let source = [paint.red * alpha, paint.green * alpha, paint.blue * alpha, alpha]
        for y in 0..<pixelHeight {
            let row = storage.advanced(by: y * storedBytesPerRow).assumingMemoryBound(to: Component.self)
            for x in 0..<pixelWidth {
                let index = y * pixelWidth + x
                let amount = CGFloat(Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)) / 255
                guard amount > 0 else { continue }
                let kept = 1 - amount * (clear || state.blend == .copy ? 1 : alpha)
                for channel in 0..<4 {
                    let value = source[channel] * amount + CGFloat(row[x * 4 + channel]) * kept
                    row[x * 4 + channel] = Component(Double(value))
                }
            }
        }
    }

    func draw(_ shape: PathCore, rule: CGPathFillRule, clear: Bool, pathFill: Bool = true,
              paint: Paint? = nil, stroked: Bool = false) {
        guard !shape.elements.isEmpty else { return }
        var paint = paint ?? state.fill
        if deferred && storedBitsPerComponent == 8 && !clear {
            // A component outside the unit range (beyond conversion error) makes
            // the content wide; the image is then half-float (memo U30).
            let components = [paint.red, paint.green, paint.blue]
            if components.contains(where: { $0 < -1 / 1024 || $0 > 1 + 1 / 1024 }) {
                widen()
            } else {
                (paint.red, paint.green, paint.blue) =
                    (Self.clamp(paint.red), Self.clamp(paint.green), Self.clamp(paint.blue))
            }
        }
        painted = true
        var coverage = rasterCoverage(shape.finiteContours, rule: rule, pathFill: pathFill)
        if isViewLayer && !clear && !stroked {
            let bounds = PathCore.rectangle(shape.finiteContours.controlBounds)
            let clipped = rasterCoverage(bounds, rule: .winding, pathFill: false)
            coverage = zip(coverage, clipped).map { roundedProduct($0, $1) }
        }
        if paint.patternSpace != nil && !clear {
            guard state.shadow == nil else { nashiUnimplemented("CGContext.setShadow(offset:blur:color:)") }
            guard storedBitsPerComponent != 32 else { nashiUnimplemented("CGContext.setFillColor(_:)") }
            drawPattern(paint, coverage: coverage)
            return
        }
        if state.shadow != nil {
            guard storedBitsPerComponent != 32 else { nashiUnimplemented("CGContext.setShadow(offset:blur:color:)") }
            castShadow(of: shape, rule: rule, clear: clear, pathFill: pathFill, alpha: paint.alpha)
        }
        compositeCoverage(coverage, paint: paint, clear: clear)
    }

    // Composites a paint over the pixels that a mask and the clip cover.
    func compositeCoverage(_ coverage: [UInt8], paint: Paint, clear: Bool) {
        if storedBitsPerComponent > 8 && layers.isEmpty {
            guard clear || state.blend == .normal || state.blend == .copy else {
                nashiUnimplemented("CGContext.setBlendMode(_:)")
            }
            if storedBitsPerComponent == 16 {
                compositeFloat(Float16.self, coverage, paint: paint, clear: clear)
            } else {
                compositeFloat(Float.self, coverage, paint: paint, clear: clear)
            }
            return
        }
        if nashiHierarchyCompositing && !clear && state.blend == .normal && paint.alpha < 1
            && drawingAlphaInfo == (drawingLittleEndian ? .premultipliedFirst : .premultipliedLast) {
            compositeHierarchyFill(coverage, paint: paint)
            return
        }
        let mode = clear ? .copy : blendOperation
        let alpha = clear ? 0 : paint.alpha * state.alpha
        // A layer on a gray bitmap truncates covered pixels under every mode.
        if mode != .normal && mode != .copy || drawsGray && !layers.isEmpty {
            let skips = drawingSkipsAlpha
            guard let mode = skips ? mode.onSkippedAlpha : mode else { return }
            func byte(_ value: CGFloat) -> Double { Double((value * alpha * 255).rounded()) / 255 }
            let source = BlendPixel(byte(paint.red), byte(paint.green), byte(paint.blue), byte(1))
            let channels = drawingChannels
            // The wrapped bytes are those of a fill that covers some pixel in part.
            let wraps = mode.wrapsGrayAlphaFill && drawsGray && storedAlphaInfo == .premultipliedLast &&
                coverage.indices.contains {
                    let amount = Self.coverageProduct(coverage[$0], state.clip?[$0] ?? 255)
                    return amount != 0 && amount != 255
                }
            for row in 0..<pixelHeight {
                for x in 0..<pixelWidth {
                    let index = row * pixelWidth + x
                    let amount = Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)
                    guard amount != 0 else { continue }
                    composite(at: row * drawingStride + x * drawingPixelBytes, channels: channels,
                              skippedByte: skips ? mode.compositesSkippedByte : nil) {
                        if storedAlphaInfo == .alphaOnly {
                            var result = $0
                            result.w = mode.compositeAlphaOnly(source: source.w, destination: $0.w,
                                                               coverage: Double(amount) / 255)
                            return result
                        }
                        if composesGrayAlpha(mode) {
                            return BlendOperation.compositeNonseparableGrayAlpha(
                                source: source, destination: $0, coverage: Double(amount) / 255)
                        }
                        if drawsGray && !mode.isNonseparable {
                            if wraps {
                                return mode.compositeWrappedGrayFill(source: source, destination: $0, coverage: amount)
                            }
                            return mode.compositeGray(source: source, destination: $0, coverage: amount,
                                                      hasAlphaByte: storedBitsPerPixel == 16)
                        }
                        return mode.composite(source: source, destination: $0, coverage: Double(amount) / 255, levels: 255)
                    }
                }
            }
            return
        }
        guard let w = Int32(exactly: pixelWidth), let h = Int32(exactly: pixelHeight),
              let stride = Int32(exactly: drawingStride) else {
            nashiUnimplemented(clear ? "CGContext.clear(_:)" : "CGContext.fill(_:)")
        }
        let monochrome = drawingPixelBytes != 4
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let littleEndian = drawingLittleEndian
        let format: pixman_format_code_t
        if littleEndian {
            format = first ? PIXMAN_a8r8g8b8 : PIXMAN_r8g8b8a8
        } else {
            format = first ? PIXMAN_b8g8r8a8 : PIXMAN_a8b8g8r8
        }
        func channel(_ value: CGFloat) -> UInt16 { UInt16((value * alpha * 255).rounded()) * 257 }
        var color = pixman_color_t(red: channel(paint.red), green: channel(paint.green),
                                  blue: channel(paint.blue), alpha: channel(1))
        let destination = monochrome ? nil
            : pixman_image_create_bits(format, w, h, drawingStorage.assumingMemoryBound(to: UInt32.self), stride)
        let source = monochrome ? nil : pixman_image_create_solid_fill(&color)
        // The solid images of partly covered runs, made once for each coverage that occurs.
        var solids: [Int: OpaquePointer] = [:]
        defer { for solid in solids.values { pixman_image_unref(solid) } }
        defer {
            if let destination { pixman_image_unref(destination) }
            if let source { pixman_image_unref(source) }
        }
        guard monochrome || (source != nil && destination != nil) else {
            nashiUnimplemented(clear ? "CGContext.clear(_:)" : "CGContext.fill(_:)")
        }
        let operation = mode == .copy ? PIXMAN_OP_SRC : PIXMAN_OP_OVER
        let pixelBytes = drawingPixelBytes
        let alphaOnly = drawingAlphaInfo.rawValue == 7
        let sourceGray = UInt8(color.red >> 8)
        let sourceAlpha = UInt8(color.alpha >> 8)
        let complement = operation == PIXMAN_OP_SRC ? 0 : 255 - Int(sourceAlpha)
        // Packed gray samples are consistent with truncating the destination contribution.
        func grayBlend(_ source: UInt8, _ destination: UInt8) -> UInt8 {
            UInt8(clamping: Int(source) + Int(destination) * complement / 255)
        }
        for row in 0..<pixelHeight {
            let bitmapRow = drawingStorage.advanced(by: row * drawingStride).assumingMemoryBound(to: UInt8.self)
            var start: Int?
            var runCoverage: UInt8 = 0
            guard let reached = Self.reach(of: coverage, row: row, width: pixelWidth) else { continue }
            for x in reached.lowerBound...reached.upperBound {
                let amount: UInt8 = x < pixelWidth ? Self.coverageProduct(coverage[row * pixelWidth + x], state.clip?[row * pixelWidth + x] ?? 255) : 0
                let covered = amount != 0
                if amount == runCoverage { continue }
                if let first = start {
                    if let source, let destination {
                        var maskColor = pixman_color_t(red: 0, green: 0, blue: 0, alpha: UInt16(runCoverage) * 257)
                        // Opaque source channels truncate during coverage scaling (U10).
                        let truncate = alpha == 1 && operation == PIXMAN_OP_OVER && runCoverage != 255
                        var scaled = color
                        if truncate {
                            func scale(_ channel: UInt16) -> UInt16 {
                                UInt16(Int(channel >> 8) * Int(runCoverage) / 255) * 257
                            }
                            scaled = pixman_color_t(red: scale(color.red), green: scale(color.green),
                                                   blue: scale(color.blue), alpha: scale(color.alpha))
                        }
                        // A coverage gives a scaled source or a mask, never both, so one key holds either.
                        let solid: OpaquePointer?
                        if runCoverage == 255 {
                            solid = nil
                        } else if let kept = solids[Int(runCoverage)] {
                            solid = kept
                        } else {
                            solid = truncate ? pixman_image_create_solid_fill(&scaled) : pixman_image_create_solid_fill(&maskColor)
                            guard solid != nil else { nashiUnimplemented("CGContext path compositing") }
                            solids[Int(runCoverage)] = solid
                        }
                        let scaledSource = truncate ? solid : nil
                        let mask = truncate ? nil : solid
                        // Pixman's source extents, including padding, must fit in signed 16 bits.
                        let maximumRun = 16_384
                        var column = first
                        while column < x {
                            let count = min(x - column, maximumRun)
                            if operation == PIXMAN_OP_SRC, let mask {
                                pixman_image_composite32(PIXMAN_OP_OUT_REVERSE, mask, nil, destination,
                                    0, 0, 0, 0, Int32(column), Int32(row), Int32(count), 1)
                                pixman_image_composite32(PIXMAN_OP_ADD, source, mask, destination,
                                    0, 0, 0, 0, Int32(column), Int32(row), Int32(count), 1)
                            } else {
                                pixman_image_composite32(operation, scaledSource ?? source, mask, destination,
                                                    0, 0, 0, 0, Int32(column), Int32(row), Int32(count), 1)
                            }
                            column += count
                        }
                    } else {
                        for column in first..<x {
                            let offset = column * pixelBytes
                            let component = alphaOnly ? sourceAlpha : sourceGray
                            bitmapRow[offset] = Self.interpolate(grayBlend(component, bitmapRow[offset]), bitmapRow[offset], runCoverage)
                            if pixelBytes == 2 {
                                bitmapRow[offset + 1] = Self.interpolate(grayBlend(sourceAlpha, bitmapRow[offset + 1]), bitmapRow[offset + 1], runCoverage)
                            }
                        }
                    }
                }
                start = covered ? x : nil
                runCoverage = amount
            }
        }
    }
    /// The columns of a row from the first that is covered to the one behind the last.
    static func reach(of coverage: [UInt8], row: Int, width: Int) -> Range<Int>? {
        coverage.withUnsafeBytes { bytes in
            var first = row * width, end = first + width
            while first + 8 <= end && bytes.loadUnaligned(fromByteOffset: first, as: UInt64.self) == 0 { first += 8 }
            while first < end && bytes[first] == 0 { first += 1 }
            if first == end { return nil }
            while end - 8 >= first && bytes.loadUnaligned(fromByteOffset: end - 8, as: UInt64.self) == 0 { end -= 8 }
            while bytes[end - 1] == 0 { end -= 1 }
            return first - row * width ..< end - row * width
        }
    }
    static func coverageProduct(_ a: UInt8, _ b: UInt8) -> UInt8 {
        UInt8(Int(a) * Int(b) / 255)
    }
    func rasterCoverage(_ shape: PathCore, rule: CGPathFillRule, pathFill: Bool,
                                quantization: PathCore.ScanQuantization? = nil,
                                size: (width: Int, height: Int)? = nil) -> [UInt8] {
        let size = size ?? (width: pixelWidth, height: pixelHeight)
        if quantization == nil, let rectangle = shape.rectangularCoverage(width: size.width, height: size.height,
                                                                          pathFill: pathFill, antialias: antialias) {
            return rectangle
        }
        let mask = shape.coverage(width: size.width, height: size.height, rule: rule, quantization: quantization)
        return antialias ? mask : mask.map { $0 == 0 ? 0 : 255 }
    }
    private static func interpolate(_ a: UInt8, _ b: UInt8, _ amount: UInt8) -> UInt8 {
        UInt8((Int(a) * Int(amount) + Int(b) * (255 - Int(amount)) + 127) / 255)
    }
    // LayerRender U8–U9: the measured fill range is one billion device units.
    private static let layerFillLimit: CGFloat = 1_000_000_000
    private static let layerRadiusExtentFactor: CGFloat = 3.05733

    private func layerFillExtentFits(_ rect: CGRect) -> Bool {
        let origin = rect.origin.applying(deviceTransform)
        let x = deviceTransform.a * rect.width, y = deviceTransform.b * rect.width
        let u = deviceTransform.c * rect.height, v = deviceTransform.d * rect.height
        guard [origin.x, origin.y, x, y, u, v].allSatisfy({ $0.isFinite }) else { return false }
        let minX = min(0, origin.x + min(0, x) + min(0, u))
        let maxX = max(0, origin.x + max(0, x) + max(0, u))
        let minY = min(0, origin.y + min(0, y) + min(0, v))
        let maxY = max(0, origin.y + max(0, y) + max(0, v))
        return maxX - minX <= Self.layerFillLimit && maxY - minY <= Self.layerFillLimit
    }

    package func fillLayerBounds(_ rect: CGRect, radius: CGFloat) {
        beginPath()
        guard validTransform, rect.origin.x.isFinite, rect.origin.y.isFinite else { return }
        if radius <= 0 {
            guard layerFillExtentFits(rect) else { return }
            // Preserve the stored extent when adding it to the origin loses precision.
            if (rect.width > 0 && rect.minX == rect.maxX) || (rect.height > 0 && rect.minY == rect.maxY) {
                saveGState()
                translateBy(x: rect.origin.x, y: rect.origin.y)
                fill(CGRect(origin: .zero, size: rect.size))
                restoreGState()
            } else {
                fill(rect)
            }
            return
        }
        if rect.width.isFinite && rect.height.isFinite {
            guard layerFillExtentFits(rect) else { return }
            let sx = CGFloat(hypot(Double(deviceTransform.a), Double(deviceTransform.b)))
            let sy = CGFloat(hypot(Double(deviceTransform.c), Double(deviceTransform.d)))
            let x = radius * sx * Self.layerRadiusExtentFactor - rect.width * sx
            let y = radius * sy * Self.layerRadiusExtentFactor - rect.height * sy
            guard x <= Self.layerFillLimit && y <= Self.layerFillLimit else { return }
        }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius,
                                              clampingRadii: false, omittingNonfiniteCorners: true).applying(deviceTransform)
        draw(shape, rule: .winding, clear: false)
    }

    package func clipLayerBounds(_ rect: CGRect, radius: CGFloat) {
        beginPath()
        guard finiteTransform, rect.origin.x.isFinite, rect.origin.y.isFinite else { return }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius,
                                              clampingRadii: false, omittingNonfiniteCorners: true).applying(deviceTransform)
        intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding)
    }

    // Cuts what `body` draws within `corners` by `outline`, covering its edge once however
    // many drawings meet there. A bitmap of other than 8 bits clips each drawing instead.
    package func drawCut(by outline: CGPath, at corners: [CGRect], _ body: () -> Void) {
        saveGState()
        defer { restoreGState() }
        addPath(outline)
        guard storedBitsPerComponent == 8, !deferred else {
            clip()
            body()
            return
        }
        let coverage = rasterCoverage(currentPath.finiteContours, rule: .winding, pathFill: false)
        beginPath()
        let boxes = corners.map { $0.applying(deviceTransform).integral.intersection(deviceBounds) }.filter { !$0.isEmpty }
        let size = drawingPixelBytes
        func eachByte(_ visit: (_ byte: Int, _ pixel: Int) -> Void) {
            for box in boxes {
                // Memory rows run downward, the context's device space upward.
                for row in (pixelHeight - Int(box.maxY))..<(pixelHeight - Int(box.minY)) {
                    for x in Int(box.minX)..<Int(box.maxX) {
                        for i in 0..<size { visit(row * drawingStride + x * size + i, row * pixelWidth + x) }
                    }
                }
            }
        }
        let bytes = drawingStorage.assumingMemoryBound(to: UInt8.self)
        var behind: [UInt8] = []
        eachByte { byte, _ in behind.append(bytes[byte]) }
        body()
        var next = behind.makeIterator()
        eachByte { byte, pixel in
            bytes[byte] = Self.interpolate(bytes[byte], next.next() ?? 0, coverage[pixel])
        }
    }

    public func fillEllipse(in rect: CGRect) {
        beginPath()
        addEllipse(in: rect)
        fillPath()
    }
    public func saveGState() { stack.append(state) }
    public func restoreGState() {
        guard let saved = stack.popLast() else { return }
        // As in replaceFill, a released pattern's callback finds the state written.
        let old = state
        state = saved
        withExtendedLifetime(old) {}
    }
    public func translateBy(x tx: CGFloat, y ty: CGFloat) { concatenate(CGAffineTransform(translationX: tx, y: ty)) }
    public func scaleBy(x sx: CGFloat, y sy: CGFloat) { concatenate(CGAffineTransform(scaleX: sx, y: sy)) }
    public func rotate(by angle: CGFloat) { concatenate(CGAffineTransform(rotationAngle: angle)) }
    public func concatenate(_ transform: CGAffineTransform) { state.transform = transform.concatenating(state.transform) }
    public func clip(to rect: CGRect) { clip(to: [rect]) }
    public func clip(to rects: [CGRect]) {
        beginPath()
        let accepted = rects.filter {
            $0.origin.x.isFinite && $0.origin.y.isFinite && !$0.size.width.isNaN && !$0.size.height.isNaN &&
                $0.size.width != -.infinity && $0.size.height != -.infinity
        }
        guard !accepted.isEmpty else { return }
        let shape = rectangles(accepted, clippedToViewport: false)
        intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding)
    }

    public func beginTransparencyLayer(auxiliaryInfo: CFDictionary?) {
        beginLayer("CGContext.beginTransparencyLayer(auxiliaryInfo:)")
    }

    public func beginTransparencyLayer(in rect: CGRect, auxiliaryInfo: CFDictionary?) {
        beginLayer("CGContext.beginTransparencyLayer(in:auxiliaryInfo:)")
        guard !rect.isInfinite else { return }
        // A null or empty rectangle bounds the layer to nothing.
        let shape = rect.isNull || rect.isEmpty ? PathCore() : rectangles([rect], clippedToViewport: false)
        let coverage = rasterCoverage(shape.finiteContours, rule: .winding, pathFill: false)
        layers[layers.count - 1].mask = coverage
        intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding)
    }

    private func beginLayer(_ operation: String) {
        let cost = NashiCostParts.begin(.paintGroups)
        defer { NashiCostParts.end(cost) }
        guard storedBitsPerComponent == 8 else { nashiUnimplemented(operation) }
        let (pixels, overflow) = pixelWidth.multipliedReportingOverflow(by: pixelHeight)
        guard !overflow, pixels <= Int.max / 4, let buffer = calloc(pixels, 4) else {
            nashiUnimplemented(operation)
        }
        layers.append(TransparencyLayer(storage: buffer))
        saveGState()
        suspendImageClip()
        state.alpha = 1
        state.blend = .normal
        state.shadow = nil
    }

    public func endTransparencyLayer() {
        guard let layer = layers.popLast() else { return }
        let cost = NashiCostParts.begin(.paintGroups, counting: false)
        defer { NashiCostParts.end(cost) }
        defer { free(layer.storage) }
        restoreGState()
        maskLayer(layer.storage)
        castLayerShadow(of: layer.storage)
        let source = layer.storage.assumingMemoryBound(to: UInt8.self)
        let destination = drawingStorage.assumingMemoryBound(to: UInt8.self)
        let pixelBytes = drawingPixelBytes
        let channels = drawingChannels
        let skips = drawingSkipsAlpha
        guard let mode = skips ? blendOperation.onSkippedAlpha : blendOperation else { return }
        let gray = pixelBytes == 2
        // Ending a layer under normal makes an RGB bitmap's skipped byte opaque.
        let skippedByte = skips ? mode.compositesSkippedByte && (gray || mode != .normal) : nil
        // Under normal, a row the layer left transparent leaves an RGB bitmap with alpha as it is. A group
        // is often a few pixels of a large bitmap, so such rows are not walked.
        let empty = mode == .normal && !skips ? [UInt8](repeating: 0, count: pixelWidth * 4) : nil
        // A normal layer on RGBA bytes is a source laid over the pixels of its rows that the clip and the
        // layer's rectangle leave: under this mode their coverage, applied inside the layer, only gates.
        if mode == .normal && !skips && channels == [0, 1, 2, 3] {
            let alpha = state.alpha
            let faded: [UInt8]? = alpha == 1 ? nil : (0..<256).map { UInt8((CGFloat($0) * alpha).rounded()) }
            source.withMemoryRebound(to: UInt32.self, capacity: pixelWidth * pixelHeight) { source in
                for row in 0..<pixelHeight {
                    if let empty, memcmp(layer.storage + row * pixelWidth * 4, empty, pixelWidth * 4) == 0 { continue }
                    let from = source + row * pixelWidth
                    let onto = (drawingStorage + row * drawingStride).assumingMemoryBound(to: UInt32.self)
                    forEachSpan(of: row, clip: state.clip, mask: layer.mask) { span in
                        nashiOverRow(from + span.lowerBound, faded: faded, on: onto + span.lowerBound, count: span.count)
                    }
                }
            }
            return
        }
        for row in 0..<pixelHeight {
            if let empty, memcmp(layer.storage + row * pixelWidth * 4, empty, pixelWidth * 4) == 0 { continue }
            for x in 0..<pixelWidth {
                var coverage = state.clip?[row * pixelWidth + x] ?? 255
                if let mask = layer.mask { coverage = Self.coverageProduct(coverage, mask[row * pixelWidth + x]) }
                guard coverage != 0 else { continue }
                let offset = (row * pixelWidth + x) * 4
                let target = row * drawingStride + x * pixelBytes
                func scaled(_ channel: Int) -> Int {
                    Int((CGFloat(source[offset + channel]) * state.alpha).rounded())
                }
                if blendOperation != .normal && blendOperation != .copy {
                    var group = BlendPixel.zero
                    for channel in 0..<4 { group[channel] = Double(scaled(channel)) / 255 }
                    if skips && group.w == 0 && mode.leavesSkippedByte(underTransparentGroupOnGray: gray) { continue }
                    composite(at: target, channels: channels, skippedByte: skippedByte) {
                        if storedAlphaInfo == .alphaOnly {
                            var result = $0
                            result.w = mode.endAlphaOnlyLayer(layer: Double(source[offset + 3]) / 255,
                                                              destination: $0.w, globalAlpha: Double(state.alpha))
                            return result
                        }
                        if composesGrayAlpha(mode) {
                            return BlendOperation.compositeNonseparableGrayAlpha(source: group, destination: $0, coverage: 1)
                        }
                        if drawsGray && !mode.isNonseparable {
                            return mode.compositeGray(clippedSource: group, destination: $0, coverage: coverage,
                                                      hasAlphaByte: storedBitsPerPixel == 16)
                        }
                        return mode.composite(clippedSource: group, destination: $0,
                                       coverage: Double(coverage) / 255, levels: 255)
                    }
                    continue
                }
                let complement = mode == .copy ? 255 - Int(coverage) : 255 - scaled(3)
                for (index, channel) in channels.enumerated() {
                    let behind = (Int(destination[target + index]) * complement + 127) / 255
                    destination[target + index] = UInt8(clamping: scaled(channel) + behind)
                    if channel == 3 && skips && !gray && mode == .normal { destination[target + index] = 255 }
                }
            }
        }
    }
    /// Calls `body` with each run of the columns of a row that both coverages leave some of.
    private func forEachSpan(of row: Int, clip: [UInt8]?, mask: [UInt8]?, _ body: (Range<Int>) -> Void) {
        guard clip != nil || mask != nil else { return body(0..<pixelWidth) }
        let base = row * pixelWidth
        func scan(_ first: UnsafeBufferPointer<UInt8>, _ second: UnsafeBufferPointer<UInt8>?) {
            func open(_ x: Int) -> Bool {
                guard let second else { return first[base + x] != 0 }
                return Self.coverageProduct(first[base + x], second[base + x]) != 0
            }
            var x = 0
            while x < pixelWidth {
                while x < pixelWidth && !open(x) { x += 1 }
                let start = x
                while x < pixelWidth && open(x) { x += 1 }
                if start < x { body(start..<x) }
            }
        }
        (clip ?? mask!).withUnsafeBufferPointer { first in
            if clip != nil, let mask { return mask.withUnsafeBufferPointer { scan(first, $0) } }
            scan(first, nil)
        }
    }
    public func clip(using rule: CGPathFillRule = .winding) {
        var shape = currentPath
        var bounds = pathBounds
        var quantization: PathCore.ScanQuantization?
        for entry in unboundedPathRectangles {
            let rect = entry.rect, transform = entry.transform
            if rect.size.width == -.infinity || rect.size.height == -.infinity {
                bounds = bounds.union(deviceBounds)
                continue
            }
            let determinant = (-transform.b * transform.c).addingProduct(transform.a, transform.d)
            guard determinant.isFinite, determinant != 0 else { continue }
            let horizontal = rect.size.width == .infinity
            let first = entry.first, second = entry.second
            guard [first.x, first.y, second.x, second.y].allSatisfy({ $0.isFinite }) else { continue }
            let far = entry.farPoint
            let bothNaN = far.x.isNaN && far.y.isNaN
            let rectangular = (far.x.isFinite && far.y.isInfinite) || (far.y.isFinite && far.x.isInfinite)
            let edgeBounds = CGRect(x: min(first.x, second.x), y: min(first.y, second.y),
                                    width: abs(first.x - second.x), height: abs(first.y - second.y))
            let reported: CGRect
            if bothNaN {
                reported = edgeBounds.intersection(deviceBounds)
            } else {
                let minX = far.x == -.infinity ? 0 : edgeBounds.minX
                let minY = far.y == -.infinity ? 0 : edgeBounds.minY
                let maxX = far.x.isInfinite ? CGFloat(pixelWidth) : edgeBounds.maxX
                let maxY = far.y.isInfinite ? CGFloat(pixelHeight) : edgeBounds.maxY
                reported = maxX >= minX && maxY >= minY
                    ? CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY).intersection(deviceBounds) : .null
            }
            // Null reported bounds do not remove coverage: the mutable
            // high-corner controls of BitmapContext paint outside them.
            if !reported.isNull { bounds = bounds.union(reported) }
            // BitmapContext's element and coverage observations associate an
            // axis-aligned ray with a finite secondary coordinate and diagonal
            // rays with nonfinite coordinates. Exact edge slopes remain open.
            let direction: CGPoint
            if rectangular {
                direction = CGPoint(x: far.x.isInfinite ? (far.x > 0 ? 1 : -1) : 0,
                                    y: far.y.isInfinite ? (far.y > 0 ? 1 : -1) : 0)
                if quantization == nil { quantization = .truncate }
            } else {
                direction = CGPoint(x: far.x == .infinity ? 1 : -1, y: far.y == .infinity ? 1 : -1)
                quantization = .fixedPoint
            }
            let distance = 2 * max(abs(first.x), abs(first.y), abs(second.x), abs(second.y), CGFloat(pixelWidth), CGFloat(pixelHeight)) + 1
            let offset = CGPoint(x: direction.x * distance, y: direction.y * distance)
            let farFirst = CGPoint(x: first.x + offset.x, y: first.y + offset.y)
            let farSecond = CGPoint(x: second.x + offset.x, y: second.y + offset.y)
            let points = horizontal ? [first, farFirst, farSecond, second] : [first, second, farSecond, farFirst]
            shape.elements.append(.move(points[0]))
            shape.elements += points.dropFirst().map { .line($0) }
            shape.elements.append(.close)
        }
        beginPath()
        guard !shape.elements.isEmpty else { return }
        intersectClip(shape, bounds: bounds, rule: rule, quantization: quantization)
    }
    func intersectClip(_ shape: PathCore, bounds: CGRect, rule: CGPathFillRule, quantization: PathCore.ScanQuantization? = nil) {
        let finiteShape = shape.finiteContours
        var mask = rasterCoverage(finiteShape, rule: rule, pathFill: false, quantization: quantization)
        intersectImageClip(path: mask)
        if let old = state.clip {
            // The new mask is empty outside its shape, so the product is taken within the shape's bounds.
            let box = finiteShape.controlBounds
            if !box.isNull {
                func pixel(_ value: CGFloat, _ count: Int) -> Int { Int(max(0, min(CGFloat(count), value))) }
                let columns = pixel(box.minX.rounded(.down) - 1, pixelWidth)..<pixel(box.maxX.rounded(.up) + 1, pixelWidth)
                // Path coordinates grow upwards, mask rows downwards.
                let rows = pixel(CGFloat(pixelHeight) - box.maxY.rounded(.up) - 1, pixelHeight)
                    ..< pixel(CGFloat(pixelHeight) - box.minY.rounded(.down) + 1, pixelHeight)
                for row in rows {
                    for i in (row * pixelWidth + columns.lowerBound)..<(row * pixelWidth + columns.upperBound) {
                        mask[i] = Self.coverageProduct(mask[i], old[i])
                    }
                }
            }
        }
        state.clip = mask
        intersectClipBounds(bounds)
    }
    func intersectClipBounds(_ bounds: CGRect) {
        state.clipBounds = (state.clipBounds ?? deviceBounds).intersection(bounds)
    }
    public func resetClip() { state.clip = nil; state.clipBounds = nil; state.imageClip = nil }
    public func beginPath() { currentPath = PathCore(); pathBounds = .null; unboundedPathRectangles = [] }
    public func move(to point: CGPoint) {
        let p = point.applying(deviceTransform)
        guard p.x.isFinite, p.y.isFinite else { return }
        currentPath.elements.append(.move(p))
        pathBounds = pathBounds.union(CGRect(origin: p, size: .zero))
    }
    public func addLine(to point: CGPoint) {
        guard !isPathEmpty else { return }
        let p = point.applying(deviceTransform)
        guard p.x.isFinite, p.y.isFinite else { return }
        currentPath.elements.append(.line(p))
        pathBounds = pathBounds.union(CGRect(origin: p, size: .zero))
    }
    public func addQuadCurve(to end: CGPoint, control: CGPoint) {
        addBezier([control, end], api: "CGContext.addQuadCurve(to:control:)") {
            .quad(control: $0[0], end: $0[1])
        }
    }
    public func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        addBezier([control1, control2, end], api: "CGContext.addCurve(to:control1:control2:)") {
            .cubic(control1: $0[0], control2: $0[1], end: $0[2])
        }
    }
    private func addBezier(_ points: [CGPoint], api: String, element: ([CGPoint]) -> PathCore.Element) {
        guard !isPathEmpty else { return }
        let device = points.map { $0.applying(deviceTransform) }
        guard device.allSatisfy({ $0.x.isFinite && $0.y.isFinite }) else { nashiUnimplemented(api) }
        appendElements([element(device)])
    }
    // The direction rule is the one CGPath records (angular_sweep_*): a sweep
    // already running the requested way keeps all its turns.
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat,
                       endAngle: CGFloat, clockwise: Bool) {
        let api = "CGContext.addArc(center:radius:startAngle:endAngle:clockwise:)"
        let turn = 2 * CGFloat.pi
        var sweep = endAngle - startAngle
        guard [center.x, center.y, radius, startAngle, sweep].allSatisfy({ $0.isFinite }),
              radius >= 0, abs(sweep) <= 1024 * turn else { nashiUnimplemented(api) }
        if !clockwise && sweep < 0 {
            sweep = sweep.truncatingRemainder(dividingBy: turn)
            if sweep < 0 { sweep += turn }
        } else if clockwise && sweep > 0 {
            if sweep == turn {
                sweep = isPathEmpty ? -turn : 0
            } else {
                sweep = sweep.truncatingRemainder(dividingBy: turn)
                if sweep > 0 { sweep -= turn }
            }
        }
        // A current point makes the arc's first element a joining line.
        let placeholder: [PathCore.Element] = isPathEmpty ? [] : [.move(.zero)]
        var arc = PathCore(elements: placeholder)
        var angle = startAngle
        repeat {
            let part = max(-turn, min(turn, sweep))
            let next = arc.elements.count
            arc.addArc(center: center, radiusX: radius, radiusY: radius, start: angle, sweep: part)
            if next > placeholder.count { arc.elements.remove(at: next) }
            angle += part
            sweep -= part
        } while sweep != 0
        let device = PathCore(elements: Array(arc.elements.dropFirst(placeholder.count))).applying(deviceTransform)
        guard device.elements.allSatisfy({ $0.points.allSatisfy { $0.x.isFinite && $0.y.isFinite } })
        else { nashiUnimplemented(api) }
        appendElements(device.elements)
    }
    private func appendElements(_ elements: [PathCore.Element]) {
        currentPath.elements += elements
        for point in elements.flatMap(\.points) {
            pathBounds = pathBounds.union(CGRect(origin: point, size: .zero))
        }
    }
    public func addRect(_ rect: CGRect) {
        guard !rect.isNull, ![rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].contains(where: { $0.isNaN }) else { return }
        appendPath(CGPath(rect: rect, transform: nil), applyingIdentity: true)
    }
    public func addEllipse(in rect: CGRect) { addPath(CGPath(ellipseIn: rect, transform: nil)) }
    public func addPath(_ path: CGPath) {
        appendPath(path, applyingIdentity: false)
    }
    private func appendPath(_ path: CGPath, applyingIdentity: Bool) {
        guard finiteTransform else { return }
        let applyTransform = deviceTransform != .identity || applyingIdentity
        currentPath.elements += (applyTransform ? path.core.applying(deviceTransform) : path.core).elements
        pathBounds = pathBounds.union(path.bounds(applying: deviceTransform))
        unboundedPathRectangles += applyTransform ? path.unboundedRectangles.map { $0.applying(deviceTransform) } : path.unboundedRectangles
    }
    public func closePath() {
        guard !isPathEmpty, currentPath.elements.last != .close else { return }
        currentPath.elements.append(.close)
    }
    public func fillPath(using rule: CGPathFillRule = .winding) {
        let shape = currentPath
        beginPath()
        draw(shape, rule: rule, clear: false)
    }
}

// Internal Swift ABI entry point for shaped glyph outlines.
@_silgen_name("_NashiFillGlyphOutlines")
@usableFromInline
internal func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])]) {
    let path = CGMutablePath()
    path.core = pathCore(from: commands)
    context.addPath(path)
    context.fillPath()
}

// Value semantics observed in docs/spec/CoreGraphics/CGPath.md.
extension CGPathElementType: RawRepresentable {
    public init?(rawValue: Int32) {
        self = unsafeBitCast(rawValue, to: CGPathElementType.self)
    }
}

public typealias CGPathApplyBlock = (UnsafePointer<CGPathElement>) -> Void

public class CGPath: Hashable {
    var core = PathCore()
    // A stroked or dashed copy is not empty even without elements, and is
    // unequal to a built path with the same ones (PathDerived U12, U21, U26).
    var isStroked = false
    // A line cut by a mask is unequal to a built path with the same elements,
    // and the lines of its open subpaths are not inside it (PathDerived U48–U52).
    var isClippedLine = false
    // So is the nonempty region a set operation answers (U29, U34, U39).
    var isRegion = false
    fileprivate var unboundedRectangles: [UnboundedRectangle] = []
    fileprivate var boundPoints: [CGPoint] = []
    var rectangleDescriptor: (bounds: CGRect, positiveOrientation: Bool)?
    var rectangleStarts: [Int] = []
    fileprivate var recognizedRect: CGRect? {
        guard let rectangleDescriptor, rectangleDescriptor.positiveOrientation else { return nil }
        return rectangleDescriptor.bounds
    }
    fileprivate var exactShapeBounds: CGRect?
    fileprivate var shapeControlBounds: CGRect?
    fileprivate var arcEnd: CGPoint?
    // A lone full turn reports the box of its untransformed rectangle under all the
    // transforms since, through a close and transformed copies.
    fileprivate var fullTurn: (rect: CGRect, transform: CGAffineTransform)?
    init() {}

    public var isEmpty: Bool { core.elements.isEmpty && !isStroked }
    public var currentPoint: CGPoint {
        if let arcEnd { return arcEnd }
        if core.elements.last == .close { return subpathStart }
        return core.elements.last?.pointList.last ?? .zero
    }
    fileprivate var subpathStart: CGPoint {
        for element in core.elements.reversed() {
            if case .move(let p) = element { return p }
        }
        return .zero
    }
    fileprivate func invalidateShape() {
        isStroked = false
        isClippedLine = false
        isRegion = false
        rectangleDescriptor = nil
        exactShapeBounds = nil
        shapeControlBounds = nil
        fullTurn = nil
        arcEnd = nil
    }
    fileprivate func appendElement(_ element: PathCore.Element) {
        invalidateShape()
        core.elements.append(element)
    }

    // isRect recognizes only exact axis alignment with positive orientation.
    // Equality distinguishes a builder rectangle under any transform.
    private static func preservesRectangleEncoding(_ t: CGAffineTransform) -> Bool {
        guard t.a.isFinite, t.b.isFinite, t.c.isFinite, t.d.isFinite else { return false }
        return (t.b == 0 && t.c == 0 && t.a != 0 && t.d != 0) ||
            (t.a == 0 && t.d == 0 && t.b != 0 && t.c != 0)
    }

    private static func preservesRectangle(_ t: CGAffineTransform) -> Bool {
        guard preservesRectangleEncoding(t) else { return false }
        return t.b == 0 ? (t.a > 0) == (t.d > 0) : (t.b > 0) != (t.c > 0)
    }

    private static func valid(_ rect: CGRect) -> Bool {
        !rect.isNull && [rect.minX, rect.minY, rect.maxX, rect.maxY, rect.width, rect.height].allSatisfy { $0.isFinite }
    }
    fileprivate func append(_ rect: CGRect, transform: CGAffineTransform, shape: (CGRect) -> PathCore) {
        guard Self.valid(rect) else { return }
        guard [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty].allSatisfy({ $0.isFinite }) else { return }
        appendShape(shape(rect), rect: rect, transform: transform)
    }
    private func appendShape(_ shape: PathCore, rect: CGRect, transform: CGAffineTransform,
                             applyTransform: Bool = true, transformedShape: PathCore? = nil) {
        let wasEmpty = core.elements.isEmpty
        invalidateShape()
        if case .move = core.elements.last { core.elements.removeLast() }
        let transformed = transformedShape ?? (applyTransform ? shape.applying(transform) : shape)
        let rectangle = shape.elements == PathCore.rectangle(rect).elements
        if rectangle {
            rectangleStarts.append(core.elements.count)
        }
        core.elements += transformed.elements
        if wasEmpty && !rect.isNull {
            shapeControlBounds = Self.shapeBounds(rect, transform: transform)
        }
        if wasEmpty && rectangle && Self.preservesRectangleEncoding(transform) {
            let bounds = rect.isNull && transformed.elements[0].pointList[0].x.isNaN ?
                CGRect(origin: transformed.elements[0].pointList[0], size: .zero) : rect.standardized.applying(transform)
            rectangleDescriptor = (bounds, Self.preservesRectangle(transform))
        }
        if wasEmpty && Self.preservesRectangle(transform) {
            exactShapeBounds = transform.isIdentity ? rect.standardized : rect.applying(transform)
        }
        guard !transformed.finiteContours.elements.isEmpty else { return }
        boundPoints += [
            CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)
        ].map { $0.applying(transform) }
    }
    fileprivate func appendRectangle(_ rect: CGRect, transform: CGAffineTransform, applyTransform: Bool = true) {
        appendShape(PathCore.rectangle(rect), rect: rect, transform: transform, applyTransform: applyTransform)
        if rect.origin.x.isFinite, rect.origin.y.isFinite,
           !rect.size.width.isNaN, !rect.size.height.isNaN,
           !rect.size.width.isFinite || !rect.size.height.isFinite {
            let first = CGPoint(x: rect.minX, y: rect.minY)
            let second = rect.size.width == .infinity
                ? CGPoint(x: rect.minX, y: rect.maxY) : CGPoint(x: rect.maxX, y: rect.minY)
            let farPoint = CGPoint(x: rect.maxX, y: rect.maxY)
            unboundedRectangles.append(UnboundedRectangle(rect: rect, transform: transform,
                first: applyTransform ? first.applying(transform) : first,
                second: applyTransform ? second.applying(transform) : second,
                farPoint: applyTransform ? farPoint.applying(transform) : farPoint))
        }
    }
    fileprivate func bounds(applying transform: CGAffineTransform) -> CGRect {
        let points = boundPoints + core.elements.flatMap { $0.pointList }
        return points.reduce(CGRect.null) { bounds, point in
            guard point.x.isFinite && point.y.isFinite else { return bounds }
            return bounds.union(CGRect(origin: point.applying(transform), size: .zero))
        }
    }
    fileprivate static func shapeBounds(_ rect: CGRect, transform t: CGAffineTransform) -> CGRect {
        let origin = CGPoint(x: rect.minX, y: rect.minY).applying(t)
        let horizontal = CGSize(width: rect.width * t.a, height: rect.width * t.b)
        let vertical = CGSize(width: rect.height * t.c, height: rect.height * t.d)
        return CGRect(x: origin.x + (min(0, horizontal.width) + min(0, vertical.width)),
                      y: origin.y + (min(0, horizontal.height) + min(0, vertical.height)),
                      width: abs(horizontal.width) + abs(vertical.width),
                      height: abs(horizontal.height) + abs(vertical.height))
    }
    // Rectangles of infinite extent report the bounds of their finite points.
    // The points of an outline stroked at a non-finite width count in neither box.
    private var isUnplaced: Bool {
        isStroked && core.elements.contains { $0.pointList.contains { !$0.x.isFinite || !$0.y.isFinite } }
    }
    public var boundingBox: CGRect {
        if isUnplaced { return bounds(applying: .identity) }
        if !unboundedRectangles.isEmpty { return bounds(applying: .identity) }
        if let shapeControlBounds { return shapeControlBounds }
        if let fullTurn { return Self.shapeBounds(fullTurn.rect, transform: fullTurn.transform) }
        if let exactShapeBounds, !exactShapeBounds.isNull || core.elements.first?.pointList.first?.x == .infinity {
            return exactShapeBounds
        }
        return PathCore.pointBounds(boundPoints + core.elements.flatMap { $0.pointList })
    }
    public var boundingBoxOfPath: CGRect {
        if isUnplaced { return core.finiteContours.curveBounds }
        if !unboundedRectangles.isEmpty { return core.finiteContours.curveBounds }
        if let exactShapeBounds, !exactShapeBounds.isNull || core.elements.first?.pointList.first?.x == .infinity {
            return exactShapeBounds
        }
        return core.valueCurveBounds
    }
    public init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        appendRectangle(rect, transform: transform?.pointee ?? .identity, applyTransform: transform != nil)
    }
    public init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        appendEllipse(rect, transform: transform?.pointee ?? .identity, preserveNull: transform == nil)
    }
    fileprivate func appendEllipse(_ rect: CGRect, transform: CGAffineTransform, preserveNull: Bool = false) {
        if rect.isNull {
            let p = rect.origin
            let shape = PathCore(elements: [.move(p)] + Array(repeating: .cubic(control1: p, control2: p, end: p), count: 4) + [.close])
            appendShape(shape, rect: rect, transform: transform, transformedShape: preserveNull ? shape : nil)
            return
        }
        guard Self.valid(rect) else { return }
        let shape = PathCore.valueEllipse(rect)
        appendShape(shape, rect: rect, transform: transform,
                    transformedShape: transform.isIdentity ? nil : PathCore.valueEllipse(rect, transform: transform))
    }
    public init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                transform: UnsafePointer<CGAffineTransform>?) {
        if rect.isNull {
            appendRectangle(rect, transform: transform?.pointee ?? .identity, applyTransform: transform != nil)
        } else {
            addRounded(rect, width: cornerWidth, height: cornerHeight, transform: transform?.pointee ?? .identity)
        }
    }

    fileprivate func addRounded(_ rect: CGRect, width: CGFloat, height: CGFloat, transform: CGAffineTransform) {
        if rect.isNull {
            appendRectangle(rect, transform: transform)
            return
        }
        append(rect, transform: transform) {
            PathCore.valueRoundedRectangle($0, radiusX: width, radiusY: height)
        }
    }

    public func isRect(_ rect: UnsafeMutablePointer<CGRect>?) -> Bool {
        guard let recognizedRect else { return false }
        rect?.pointee = recognizedRect
        return true
    }

    public func applyWithBlock(_ block: CGPathApplyBlock) {
        for element in core.elements {
            var points = element.pointList
            if points.isEmpty { points.append(.zero) }
            points.withUnsafeMutableBufferPointer { buffer in
                var value = CGPathElement(type: element.elementType, points: buffer.baseAddress!)
                withUnsafePointer(to: &value, block)
            }
        }
    }
    public func apply(info: UnsafeMutableRawPointer?, function: CGPathApplierFunction) {
        applyWithBlock { function(info, $0) }
    }
    public func contains(_ point: CGPoint, using rule: CGPathFillRule = .winding,
                         transform: CGAffineTransform = .identity) -> Bool {
        core.finiteContours.contains(point.applying(transform), rule: rule == .winding ? .winding : .evenOdd,
                                     includingBoundary: true, includingOpenLines: !isClippedLine,
                                     asPathQuery: true)
    }
    func transfer(to result: CGPath, transform: CGAffineTransform?) {
        result.isStroked = isStroked
        result.isClippedLine = isClippedLine
        result.isRegion = isRegion
        result.core = transform.map { core.applying($0) } ?? core
        result.boundPoints = transform.map { t in boundPoints.map { $0.applying(t) } } ?? boundPoints
        result.unboundedRectangles = transform.map { t in unboundedRectangles.map { $0.applying(t) } } ?? unboundedRectangles
        result.arcEnd = arcEnd.map { p in transform.map { p.applying($0) } ?? p }
        let t = transform ?? .identity
        if [t.a, t.b, t.c, t.d, t.tx, t.ty].allSatisfy(\.isFinite) {
            result.fullTurn = fullTurn.map { ($0.rect, $0.transform.concatenating(t)) }
        }
        if let t = transform {
            if t.isIdentity { result.shapeControlBounds = shapeControlBounds }
            else if let exactShapeBounds, !exactShapeBounds.isNull {
                result.shapeControlBounds = Self.shapeBounds(exactShapeBounds, transform: t)
            }
            result.rectangleStarts = rectangleStarts
            if Self.preservesRectangleEncoding(t) {
                result.rectangleDescriptor = rectangleDescriptor.map {
                    ($0.bounds.applying(t), $0.positiveOrientation == Self.preservesRectangle(t))
                }
            }
            if Self.preservesRectangle(t) {
                result.exactShapeBounds = exactShapeBounds.map { t.isIdentity ? $0 : $0.applying(t) }
            }
        } else {
            result.rectangleStarts = rectangleStarts
            result.rectangleDescriptor = rectangleDescriptor
            result.exactShapeBounds = exactShapeBounds
            result.shapeControlBounds = shapeControlBounds
        }
    }
    public func copy() -> CGPath? {
        let result = CGPath()
        transfer(to: result, transform: nil)
        return result
    }
    public func mutableCopy() -> CGMutablePath? { mutableCopy(using: nil) }
    public func mutableCopy(using transform: UnsafePointer<CGAffineTransform>?) -> CGMutablePath? {
        let result = CGMutablePath()
        transfer(to: result, transform: transform?.pointee)
        return result
    }
    public static func == (lhs: CGPath, rhs: CGPath) -> Bool {
        if lhs === rhs { return true }
        guard lhs.isStroked == rhs.isStroked, lhs.isClippedLine == rhs.isClippedLine,
              lhs.isRegion == rhs.isRegion else { return false }
        guard lhs.core.elements == rhs.core.elements else { return false }
        if lhs.rectangleStarts == rhs.rectangleStarts && lhs.recognizedRect == rhs.recognizedRect {
            return true
        }
        // A second subpath capable of enclosing an area makes the paths
        // compare by their elements, even before the subpath is closed.
        return lhs.hasMultipleFillableSubpaths
    }

    private var hasMultipleFillableSubpaths: Bool {
        var pointCount = 0
        var subpathCount = 0
        for element in core.elements {
            switch element {
            case .move, .close:
                pointCount = 1
            default:
                guard pointCount < 3 else { continue }
                pointCount += element.pointList.count
                if pointCount >= 3 {
                    subpathCount += 1
                    if subpathCount == 2 { return true }
                }
            }
        }
        return false
    }

    public func hash(into hasher: inout Hasher) { hasher.combine(core.elements) }
}

public final class CGMutablePath: CGPath {
    public override init() { super.init() }
    public func move(to point: CGPoint, transform: CGAffineTransform = .identity) {
        let p = point.applying(transform)
        guard p.x.isFinite && p.y.isFinite else { return }
        if case .move = core.elements.last { core.elements.removeLast() }
        appendElement(.move(p))
    }
    public func addLine(to point: CGPoint, transform: CGAffineTransform = .identity) {
        let p = point.applying(transform)
        guard !core.elements.isEmpty, p.x.isFinite && p.y.isFinite else { return }
        appendElement(.line(p))
    }
    public func addQuadCurve(to point: CGPoint, control: CGPoint, transform: CGAffineTransform = .identity) {
        let p = point.applying(transform)
        guard !core.elements.isEmpty, p.x.isFinite && p.y.isFinite else { return }
        appendElement(.quad(control: control.applying(transform), end: p))
    }
    public func addCurve(to point: CGPoint, control1: CGPoint, control2: CGPoint, transform: CGAffineTransform = .identity) {
        let p = point.applying(transform)
        guard !core.elements.isEmpty, p.x.isFinite && p.y.isFinite else { return }
        appendElement(.cubic(control1: control1.applying(transform), control2: control2.applying(transform), end: p))
    }
    public func closeSubpath() {
        guard !core.elements.isEmpty, core.elements.last != .close else { return }
        let turn = fullTurn
        appendElement(.close)
        fullTurn = turn
    }
    public func addLines(between points: [CGPoint], transform: CGAffineTransform = .identity) {
        guard let first = points.first else { return }
        // The array operation starts a distinct subpath.
        let p = first.applying(transform)
        if p.x.isFinite && p.y.isFinite { appendElement(.move(p)) }
        for point in points.dropFirst() { addLine(to: point, transform: transform) }
    }
    public func addPath(_ path: CGPath, transform: CGAffineTransform = .identity) {
        guard !path.core.elements.isEmpty else { return }
        let snapshot = CGPath()
        path.transfer(to: snapshot, transform: transform)
        let wasEmpty = core.elements.isEmpty
        invalidateShape()
        if snapshot.core.elements.count > 1, case .move = core.elements.last { core.elements.removeLast() }
        let offset = core.elements.count
        rectangleStarts += snapshot.rectangleStarts.map { $0 + offset }
        core.elements += snapshot.core.elements
        boundPoints += snapshot.boundPoints
        unboundedRectangles += snapshot.unboundedRectangles
        arcEnd = snapshot.arcEnd
        if wasEmpty {
            rectangleDescriptor = snapshot.rectangleDescriptor
            exactShapeBounds = snapshot.exactShapeBounds
            shapeControlBounds = snapshot.shapeControlBounds
            fullTurn = snapshot.fullTurn
        }
    }
    public func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        appendRectangle(rect, transform: transform)
    }
    public func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) {
        for rect in rects { addRect(rect, transform: transform) }
    }
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        appendEllipse(rect, transform: transform)
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                               transform: CGAffineTransform = .identity) {
        addRounded(rect, width: cornerWidth.isNaN ? rect.width / 2 : cornerWidth,
                   height: cornerHeight.isNaN ? rect.height / 2 : cornerHeight, transform: transform)
    }
    public func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, delta: CGFloat,
                               transform: CGAffineTransform = .identity) {
        addSweep(center: center, radius: radius, startAngle: startAngle, delta: delta, transform: transform,
                 transformsFullTurnBox: false)
    }
    // addArc from 0 to 2 pi asks for the transformed box, whatever angle it then sweeps from.
    private func addSweep(center: CGPoint, radius: CGFloat, startAngle: CGFloat, delta: CGFloat,
                          transform: CGAffineTransform, transformsFullTurnBox: Bool) {
        guard startAngle.isFinite, !delta.isInfinite else { return }
        let shape = PathCore.valueArc(center: center, radiusX: radius, radiusY: radius,
                                      start: startAngle, sweep: delta.isNaN ? 0 : delta)
        guard let first = shape.elements.first?.pointList.first else { return }
        let wasEmpty = core.elements.isEmpty
        appendElement(core.elements.isEmpty ? .move(first.applying(transform)) : .line(first.applying(transform)))
        core.elements += shape.elements.dropFirst().map { $0.applying(transform) }
        // That full turn, alone on a path, reports the transformed box of its untransformed points.
        let points = shape.elements.flatMap(\.pointList)
        if wasEmpty, transformsFullTurnBox, [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty].allSatisfy(\.isFinite),
           points.allSatisfy({ $0.x.isFinite && $0.y.isFinite }) {
            fullTurn = (PathCore.pointBounds(points), transform)
        }
        if delta.isFinite {
            arcEnd = CGPoint(x: center.x + radius * CGFloat(cos(Double(startAngle + delta))),
                             y: center.y + radius * CGFloat(sin(Double(startAngle + delta)))).applying(transform)
        }
    }
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat,
                       clockwise: Bool, transform: CGAffineTransform = .identity) {
        var start = startAngle
        var delta = endAngle - startAngle
        if delta.isFinite {
            if clockwise && delta > 0 {
                let remainder = delta.truncatingRemainder(dividingBy: 2 * .pi)
                // Whole turns against the direction add no curve, except one turn onto an empty path.
                delta = remainder == 0 && (delta > 2 * .pi || !core.elements.isEmpty) ? 0 : remainder - 2 * .pi
                start = endAngle - delta
            } else if !clockwise && delta < 0 {
                delta = delta.truncatingRemainder(dividingBy: 2 * .pi)
                if delta < 0 { delta += 2 * .pi }
            }
        }
        addSweep(center: center, radius: radius, startAngle: start, delta: delta, transform: transform,
                 transformsFullTurnBox: startAngle == 0 && endAngle == 2 * .pi)
    }
    public func addArc(tangent1End t1: CGPoint, tangent2End t2: CGPoint, radius: CGFloat,
                       transform: CGAffineTransform = .identity) {
        guard !core.elements.isEmpty else { return }
        let start = currentPoint.applying(transform.inverted())
        if start == t1 {
            addLine(to: t1, transform: transform)
            addCurve(to: t1, control1: t1, control2: t1, transform: transform)
            return
        }
        let arc = PathCore.tangentArc(from: start, corner: t1, to: t2, radius: radius)
        guard let first = arc.elements.first?.pointList.first else { return }
        addLine(to: first, transform: transform)
        core.elements += arc.elements.dropFirst().map { $0.applying(transform) }

    }
}

// Raw values from BitmapContext/enum_values (spec memo U6).
public enum CGPathFillRule: Int {
    case winding = 0
    case evenOdd = 1
}

@frozen
public struct CGBlendMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    // The complete named domain (BlendModes memo U1); other raw values draw as normal.
    public static let normal = Self(rawValue: 0)!
    public static let multiply = Self(rawValue: 1)!
    public static let screen = Self(rawValue: 2)!
    public static let overlay = Self(rawValue: 3)!
    public static let darken = Self(rawValue: 4)!
    public static let lighten = Self(rawValue: 5)!
    public static let colorDodge = Self(rawValue: 6)!
    public static let colorBurn = Self(rawValue: 7)!
    public static let softLight = Self(rawValue: 8)!
    public static let hardLight = Self(rawValue: 9)!
    public static let difference = Self(rawValue: 10)!
    public static let exclusion = Self(rawValue: 11)!
    public static let hue = Self(rawValue: 12)!
    public static let saturation = Self(rawValue: 13)!
    public static let color = Self(rawValue: 14)!
    public static let luminosity = Self(rawValue: 15)!
    public static let clear = Self(rawValue: 16)!
    public static let copy = Self(rawValue: 17)!
    public static let sourceIn = Self(rawValue: 18)!
    public static let sourceOut = Self(rawValue: 19)!
    public static let sourceAtop = Self(rawValue: 20)!
    public static let destinationOver = Self(rawValue: 21)!
    public static let destinationIn = Self(rawValue: 22)!
    public static let destinationOut = Self(rawValue: 23)!
    public static let destinationAtop = Self(rawValue: 24)!
    public static let xor = Self(rawValue: 25)!
    public static let plusDarker = Self(rawValue: 26)!
    public static let plusLighter = Self(rawValue: 27)!
}

@frozen
public struct CGImageAlphaInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable,
    CaseIterable, CustomDebugStringConvertible {
    public let rawValue: UInt32
    public init?(rawValue: UInt32) { self.rawValue = rawValue }

    public static let none = Self(rawValue: 0)!
    public static let first = Self(rawValue: 4)!
    public static let noneSkipFirst = Self(rawValue: 6)!
    public static let alphaOnly = Self(rawValue: 7)!
    public static let premultipliedLast = Self(rawValue: 1)!
    public static let premultipliedFirst = Self(rawValue: 2)!
    public static let last = Self(rawValue: 3)!
    public static let noneSkipLast = Self(rawValue: 5)!

    // The complete ordered domain is recorded by alpha_case_collection (memo U6).
    public static var allCases: [Self] { (UInt32(0)...7).map { Self(rawValue: $0)! } }
    public var debugDescription: String { rawValue < 8 ? ["none", "premultipliedLast", "premultipliedFirst", "last", "first", "noneSkipLast", "noneSkipFirst", "alphaOnly"][Int(rawValue)] : "init(rawValue: \(rawValue))" }
}

@frozen
public struct CGBitmapInfo: OptionSet, Sendable, BitwiseCopyable,
    CustomDebugStringConvertible, CustomReflectable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static let alphaInfoMask = Self(rawValue: 31)
    public static let floatInfoMask = Self(rawValue: 3840)
    public static let byteOrderMask = Self(rawValue: 28672)
    public static let floatComponents = Self(rawValue: 256)
    public static let byteOrderDefault: Self = []
    public static let byteOrder16Little = Self(rawValue: 4096)
    public static let byteOrder32Little = Self(rawValue: 8192)
    public static let byteOrder16Big = Self(rawValue: 12288)
    public static let byteOrder32Big = Self(rawValue: 16384)
    public var debugDescription: String { let alpha = CGImageAlphaInfo(rawValue: rawValue & 31)!.debugDescription
        let flags = rawValue & 3840
        let component = flags == 0 ? "integer" : flags == 256 ? "float" : "init(rawValue: \(flags))"
        let order = CGImageByteOrderInfo(rawValue: rawValue & 28672)!.debugDescription
        let pixel = CGImagePixelFormatInfo(rawValue: rawValue & 983040)!.debugDescription
        return "CGBitmapInfo(alpha: .\(alpha), component: .\(component), byteOrder: .\(order), pixelFormat: .\(pixel))" }
    public var customMirror: Mirror { nashiUnimplemented("CGBitmapInfo.customMirror") }
}

public extension CGContext {
    func makeImage() -> CGImage? {
        backsLayer ? nil : bitmapImage()
    }

    internal func bitmapImage() -> CGImage? {
        if deferred && !painted { return blankImage() }
        // The image of a 32-bit floating-point bitmap is not determined.
        guard storedBitsPerComponent != 32 else { nashiUnimplemented("CGContext.makeImage()") }
        let bytes = Data(bytes: storage, count: storedBytesPerRow * pixelHeight)
        guard let provider = CGDataProvider(bytes: bytes) else { return nil }
        if storedAlphaInfo == .alphaOnly {
            return [CGFloat(1), 0].withUnsafeBufferPointer {
                CGImage(maskWidth: pixelWidth, height: pixelHeight, bitsPerComponent: storedBitsPerComponent,
                        bitsPerPixel: storedBitsPerPixel, bytesPerRow: storedBytesPerRow, provider: provider,
                        decode: $0.baseAddress, shouldInterpolate: true)
            }
        }
        guard let space = storedColorSpace else { return nil }
        return CGImage(width: pixelWidth, height: pixelHeight, bitsPerComponent: storedBitsPerComponent,
                       bitsPerPixel: storedBitsPerPixel, bytesPerRow: storedBytesPerRow, space: space,
                       bitmapInfo: storedBitmapInfo, provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
    }

    // Nothing was drawn into a deferred bitmap: its image is gray, with alpha
    // unless opaque (UIGraphicsImageRenderer memo U30).
    private func blankImage() -> CGImage? {
        let opaque = storedAlphaInfo == .noneSkipLast
        let pixelBytes = opaque ? 1 : 2
        let stride = (pixelWidth * pixelBytes + 31) & ~31
        guard let provider = CGDataProvider(bytes: Data(count: stride * pixelHeight)) else { return nil }
        return CGImage(width: pixelWidth, height: pixelHeight, bitsPerComponent: 8, bitsPerPixel: pixelBytes * 8,
                       bytesPerRow: stride, space: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!,
                       bitmapInfo: CGBitmapInfo(rawValue: (opaque ? CGImageAlphaInfo.none : .premultipliedLast).rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}

// Internal Swift ABI entry points for UIKit's view drawing.
@_silgen_name("_NashiBeginViewDrawing")
@usableFromInline
internal func nashiBeginViewDrawing(_ context: CGContext) { context.beginViewDrawing() }

@_silgen_name("_NashiViewDrew")
@usableFromInline
internal func nashiViewDrew(_ context: CGContext) -> Bool { context.drewSinceViewDrawingBegan }

// Internal Swift ABI entry point for UIKit's image renderer.
@_silgen_name("_NashiEnableHierarchyCompositing")
@usableFromInline
internal func nashiEnableHierarchyCompositing(_ context: CGContext) {
    context.nashiHierarchyCompositing = true
}
