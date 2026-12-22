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

// ImageDrawing memo U1: named raw values and open raw-value domain.
@frozen public struct CGInterpolationQuality: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }
    public static let `default` = Self(rawValue: 0)!
    public static let none = Self(rawValue: 1)!
    public static let low = Self(rawValue: 2)!
    public static let medium = Self(rawValue: 4)!
    public static let high = Self(rawValue: 3)!
}

// One axis of a layer's piecewise bitmap mapping. Coordinates and scale
// describe the selected source interval, in source pixels.
package struct LayerImageAxisSample {
    package let coordinate: CGFloat
    package let offset: Int
    package let count: Int
    package let deviceScale: CGFloat

    package init(coordinate: CGFloat, offset: Int, count: Int, deviceScale: CGFloat) {
        self.coordinate = coordinate
        self.offset = offset
        self.count = count
        self.deviceScale = deviceScale
    }
}

// Each returned axis depends only on its corresponding coordinate. Alignment
// may depend on both coordinates.
// A missing axis sample lies outside the image and draws nothing.
package typealias LayerImageSourceMap = (CGFloat, CGFloat) -> (LayerImageAxisSample?, LayerImageAxisSample?, Bool)

public final class CGContext: Hashable {
    private struct ImageAxisFilter {
        var offset = 0
        var left = 0
        var right = 0
        var phase: (CGFloat, CGFloat) = (1, 0)
        var nearest: (CGFloat, CGFloat) = (1, 0)
        var useNearestWhenAligned = false
        var coefficients: [(Int, CGFloat)] = []

        var count: Int { coefficients.isEmpty ? 2 : coefficients.count }

        func tap(_ index: Int, aligned: Bool) -> (Int, CGFloat) {
            if !coefficients.isEmpty { return coefficients[index] }
            let weights = aligned && useNearestWhenAligned ? nearest : phase
            return index == 0 ? (left, weights.0) : (right, weights.1)
        }
    }

    package private(set) var imageWeightComputations = 0
    package private(set) var imageComponentConversions = 0

    struct Paint {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 1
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
        var quality = CGInterpolationQuality.default
    }

    private struct TransparencyLayer {
        let storage: UnsafeMutableRawPointer
    }

    var state = State()
    private var allowsAntialiasing = true
    private var antialias: Bool { state.shouldAntialias && allowsAntialiasing }
    private(set) var currentPath = PathCore()
    private var pathBounds = CGRect.null
    private var unboundedPathRectangles: [UnboundedRectangle] = []
    var hasUnboundedPathRectangles: Bool { !unboundedPathRectangles.isEmpty }
    private var stack: [State] = []
    private var layers: [TransparencyLayer] = []
    private var storage: UnsafeMutableRawPointer
    private var ownsStorage: Bool
    private let pixelWidth: Int
    private let pixelHeight: Int
    private var storedBitsPerComponent: Int
    private var storedBitsPerPixel: Int
    private var storedBytesPerRow: Int
    private var storedColorSpace: CGColorSpace?
    private var storedBitmapInfo: CGBitmapInfo
    private var storedAlphaInfo: CGImageAlphaInfo
    // A renderer context that picks its image format from what is drawn
    // (UIGraphicsImageRenderer memo U30). It reports no bitmap.
    private var deferred = false
    private var painted = false
    public var width: Int { deferred ? 0 : pixelWidth }
    public var height: Int { deferred ? 0 : pixelHeight }
    public var bitsPerComponent: Int { deferred ? 0 : storedBitsPerComponent }
    public var bitsPerPixel: Int { deferred ? 0 : storedBitsPerPixel }
    public var bytesPerRow: Int { deferred ? 0 : storedBytesPerRow }
    public var colorSpace: CGColorSpace? { deferred ? nil : storedColorSpace }
    public var bitmapInfo: CGBitmapInfo { deferred ? [] : storedBitmapInfo }
    public var alphaInfo: CGImageAlphaInfo { deferred ? .none : storedAlphaInfo }
    public var interpolationQuality: CGInterpolationQuality {
        get { state.quality }
        set { state.quality = newValue }
    }

    public init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                 bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace,
                 bitmapInfo: UInt32) {
        let alpha = CGImageAlphaInfo(rawValue: bitmapInfo & 31)!
        let order = bitmapInfo & ~UInt32(31)
        guard width > 0, height > 0 else { return nil }
        if bitsPerComponent == 5, space == CGColorSpaceCreateDeviceRGB(),
           alpha == .premultipliedLast, order == 0 { return nil }
        let rgb = space == CGColorSpaceCreateDeviceRGB() || space.name == CGColorSpace.sRGB
            || space.name == CGColorSpace.displayP3
        let gray = space == CGColorSpaceCreateDeviceGray()
        guard bitsPerComponent == 8, rgb || gray, alpha.rawValue <= 7,
              [UInt32(0), 4096, 8192, 12288, 16384].contains(order) else {
            nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)")
        }
        let rgbFormat = rgb && [UInt32(1), 2, 5, 6].contains(alpha.rawValue)
            && (order == 0 || order == 8192 || order == CGBitmapInfo.byteOrder32Big.rawValue)
        let grayFormat = gray && [UInt32(0), 1, 5, 7].contains(alpha.rawValue) && order == 0
        guard rgbFormat || grayFormat, data == nil || bytesPerRow != 0 else { return nil }
        let pixelBytes = rgb ? 4 : (alpha.rawValue == 0 || alpha.rawValue == 7 ? 1 : 2)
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

    // Whether fill colors keep components outside the unit range.
    private var keepsExtendedColors: Bool { deferred || storedBitsPerComponent == 16 }

    deinit {
        for layer in layers { free(layer.storage) }
        if ownsStorage { free(storage) }
    }

    private var drawingStorage: UnsafeMutableRawPointer { layers.last?.storage ?? storage }
    private var drawingStride: Int { layers.isEmpty ? storedBytesPerRow : pixelWidth * 4 }
    private var drawingPixelBytes: Int { layers.isEmpty ? storedBitsPerPixel / 8 : 4 }
    private var drawingAlphaInfo: CGImageAlphaInfo { layers.isEmpty ? storedAlphaInfo : .premultipliedLast }
    private var drawingLittleEndian: Bool { layers.isEmpty && storedBitmapInfo.rawValue & ~UInt32(31) == 8192 }

    public static func == (lhs: CGContext, rhs: CGContext) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    public var data: UnsafeMutableRawPointer? { storage }
    public var ctm: CGAffineTransform { state.transform }
    // The device space of a bitmap has its origin at the top left (memo U11, U13
    // and U30 of UIGraphicsImageRenderer).
    public var userSpaceToDeviceSpaceTransform: CGAffineTransform {
        deferred ? ctm : ctm.concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0,
                                                             ty: CGFloat(pixelHeight)))
    }
    private var deviceBounds: CGRect { CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight) }
    public var boundingBoxOfClipPath: CGRect {
        let bounds = state.clipBounds ?? deviceBounds
        return transformDeterminant == 0 ? bounds : bounds.applying(ctm.inverted())
    }
    public var isPathEmpty: Bool { currentPath.elements.isEmpty }
    public var path: CGPath? {
        guard !isPathEmpty else { return nil }
        guard validTransform else { nashiUnimplemented("CGContext.path") }
        let result = CGPath()
        let inverse = ctm.inverted()
        result.core = ctm == .identity ? currentPath : currentPath.applying(inverse)
        result.unboundedRectangles = ctm == .identity ? unboundedPathRectangles :
            unboundedPathRectangles.map { $0.applying(inverse) }
        result.boundPoints = result.core.finiteContours.elements.flatMap(\.points)
        return result
    }

    private static func clamp(_ value: CGFloat) -> CGFloat {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    public func setFillColor(_ color: CGColor) {
        state.fill = paint(color, api: "CGContext.setFillColor(_:)")
    }
    public func setFillColor(gray: CGFloat, alpha: CGFloat) {
        state.fill = paint(gray: gray, alpha: alpha)
    }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        state.fill = paint(red: red, green: green, blue: blue, alpha: alpha,
                           api: "CGContext.setFillColor(red:green:blue:alpha:)")
    }
    // A deferred or half-float bitmap keeps components outside the unit range.
    func paint(_ color: CGColor, api: String) -> Paint {
        let space = keepsExtendedColors ? CGColorSpace(name: CGColorSpace.extendedSRGB) : storedColorSpace
        guard let destination = space,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let components = converted.components else {
            nashiUnimplemented(api)
        }
        if destination.model == .monochrome { return paint(gray: components[0], alpha: converted.alpha) }
        let kept = keepsExtendedColors && components.allSatisfy { $0.isFinite }
        if !kept && destination.name != CGColorSpace.displayP3 {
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
        guard storedColorSpace?.name != CGColorSpace.displayP3 else { nashiUnimplemented(api) }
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
    public func setShouldAntialias(_ shouldAntialias: Bool) { state.shouldAntialias = shouldAntialias }
    public func setAllowsAntialiasing(_ allowsAntialiasing: Bool) { self.allowsAntialiasing = allowsAntialiasing }
    public func setAlpha(_ alpha: CGFloat) { state.alpha = Self.clamp(alpha) }
    public func setBlendMode(_ mode: CGBlendMode) {
        guard mode == .normal || mode == .copy else { nashiUnimplemented("CGContext.setBlendMode(_:)") }
        state.blend = mode
    }
    public func fill(_ rect: CGRect) { fill([rect]) }
    public func fill(_ rects: [CGRect]) { drawRectangles(rects, clear: false) }
    public func clear(_ rect: CGRect) { drawRectangles([rect], clear: true) }

    var finiteTransform: Bool {
        [ctm.a, ctm.b, ctm.c, ctm.d, ctm.tx, ctm.ty].allSatisfy { $0.isFinite }
    }
    private var transformDeterminant: CGFloat { (-ctm.b * ctm.c).addingProduct(ctm.a, ctm.d) }
    var validTransform: Bool {
        finiteTransform && transformDeterminant.isFinite && transformDeterminant != 0
    }

    private func rectangles(_ rects: [CGRect], clippedToViewport: Bool = true) -> PathCore {
        guard clippedToViewport ? validTransform : finiteTransform else { return PathCore() }
        let viewport = validTransform ? deviceBounds.applying(ctm.inverted()) : deviceBounds
        var result = PathCore()
        for rect in rects {
            if rect.isInfinite && validTransform { return PathCore.rectangle(deviceBounds) }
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
            result.elements += PathCore.rectangle(visible).applying(ctm).elements
        }
        return result
    }

    private func drawRectangles(_ rects: [CGRect], clear: Bool) {
        beginPath()
        draw(rectangles(rects), rule: .winding, clear: clear, pathFill: false)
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
                let amount = CGFloat(Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)) / 255
                guard amount > 0 else { continue }
                let sourceAlpha = alpha * amount
                let offset = y * drawingStride + x * 4
                for channel in 0..<3 {
                    let byte = offset + (drawingLittleEndian ? 2 - channel : channel)
                    let value = premultiplied[channel] * amount * 255 + CGFloat(bytes[byte]) * (1 - sourceAlpha)
                    bytes[byte] = UInt8(clamping: Int(value.rounded()))
                }
                let value = sourceAlpha * 255 + CGFloat(bytes[offset + 3]) * (1 - sourceAlpha)
                bytes[offset + 3] = UInt8(clamping: Int(value.rounded()))
            }
        }
    }

    private func compositeHalfFloat(_ coverage: [UInt8], paint: Paint, clear: Bool) {
        let alpha = clear ? 0 : paint.alpha * state.alpha
        let source = [paint.red * alpha, paint.green * alpha, paint.blue * alpha, alpha]
        for y in 0..<pixelHeight {
            let row = storage.advanced(by: y * storedBytesPerRow).assumingMemoryBound(to: Float16.self)
            for x in 0..<pixelWidth {
                let index = y * pixelWidth + x
                let amount = CGFloat(Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)) / 255
                guard amount > 0 else { continue }
                let kept = 1 - amount * (clear || state.blend == .copy ? 1 : alpha)
                for channel in 0..<4 {
                    let value = source[channel] * amount + CGFloat(row[x * 4 + channel]) * kept
                    row[x * 4 + channel] = Float16(Double(value))
                }
            }
        }
    }

    func draw(_ shape: PathCore, rule: CGPathFillRule, clear: Bool, pathFill: Bool = true,
              paint: Paint? = nil) {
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
        let coverage = rasterCoverage(shape.finiteContours, rule: rule, pathFill: pathFill)
        if storedBitsPerComponent == 16 && layers.isEmpty {
            compositeHalfFloat(coverage, paint: paint, clear: clear)
            return
        }
        if nashiHierarchyCompositing && !clear && state.blend == .normal && paint.alpha < 1
            && drawingAlphaInfo == (drawingLittleEndian ? .premultipliedFirst : .premultipliedLast) {
            compositeHierarchyFill(coverage, paint: paint)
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
        let alpha = clear ? 0 : paint.alpha * state.alpha
        func channel(_ value: CGFloat) -> UInt16 { UInt16((value * alpha * 255).rounded()) * 257 }
        var color = pixman_color_t(red: channel(paint.red), green: channel(paint.green),
                                  blue: channel(paint.blue), alpha: channel(1))
        let destination = monochrome ? nil
            : pixman_image_create_bits(format, w, h, drawingStorage.assumingMemoryBound(to: UInt32.self), stride)
        let source = monochrome ? nil : pixman_image_create_solid_fill(&color)
        defer {
            if let destination { pixman_image_unref(destination) }
            if let source { pixman_image_unref(source) }
        }
        guard monochrome || (source != nil && destination != nil) else {
            nashiUnimplemented(clear ? "CGContext.clear(_:)" : "CGContext.fill(_:)")
        }
        let operation = clear || state.blend == .copy ? PIXMAN_OP_SRC : PIXMAN_OP_OVER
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
            for x in 0...pixelWidth {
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
                        let scaledSource = truncate ? pixman_image_create_solid_fill(&scaled) : nil
                        defer { if let scaledSource { pixman_image_unref(scaledSource) } }
                        guard !truncate || scaledSource != nil else { nashiUnimplemented("CGContext path compositing") }
                        let mask = runCoverage == 255 || truncate ? nil : pixman_image_create_solid_fill(&maskColor)
                        guard runCoverage == 255 || truncate || mask != nil else {
                            nashiUnimplemented("CGContext path compositing")
                        }
                        defer { if let mask { pixman_image_unref(mask) } }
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
    // ImageDrawing N1–N2 and U24–U26: sample in user space, convert to
    // premultiplied RGBA, and composite through the bitmap's existing Pixman path.
    public func draw(_ image: CGImage, in rect: CGRect, byTiling: Bool = false) {
        drawImage(image, in: rect, byTiling: byTiling, allowScaling: false)
    }

    package func drawLayerImage(_ image: CGImage, in rect: CGRect,
                                sourceMap: LayerImageSourceMap? = nil) {
        drawImage(image, in: rect, byTiling: false, allowScaling: true, sourceMap: sourceMap)
    }

    private func drawImage(_ image: CGImage, in rect: CGRect, byTiling: Bool, allowScaling: Bool,
                           sourceMap: LayerImageSourceMap? = nil) {
        imageWeightComputations = 0
        imageComponentConversions = 0
        guard validTransform, !rect.isNull, !rect.isInfinite,
              rect.origin.x.isFinite, rect.origin.y.isFinite,
              rect.size.width.isFinite, rect.size.height.isFinite else { return }
        let rect = rect.standardized
        guard !rect.isEmpty else { return }
        // LayerContents U29: a layer draws a mask as white with the inverse coverage.
        let isMask = image.isMask
        guard drawingPixelBytes == 4,
              !isMask || (allowScaling && image.bitsPerComponent == 8 && image.bitsPerPixel == 8),
              let space = isMask ? CGColorSpaceCreateDeviceGray() : image.colorSpace,
              let bytes = image.dataProvider?.data,
              image.decode == nil,
              !image.bitmapInfo.contains(.floatComponents) || image.bitsPerComponent == 16,
              [CGColorSpaceModel.rgb, .monochrome, .indexed].contains(space.model),
              [8, 16].contains(image.bitsPerComponent),
              let w = Int32(exactly: pixelWidth), let h = Int32(exactly: pixelHeight),
              let stride = Int32(exactly: drawingStride),
              pixelWidth <= 16_384 else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
        let sampleSpace = space.model == .indexed ? space.baseColorSpace : space
        guard let sampleSpace,
              sampleSpace == CGColorSpaceCreateDeviceRGB() || sampleSpace.name == CGColorSpace.sRGB ||
              sampleSpace.name == CGColorSpace.extendedSRGB || sampleSpace.name == CGColorSpace.displayP3 ||
              (space.model != .indexed && (sampleSpace == CGColorSpaceCreateDeviceGray() ||
               sampleSpace.name == CGColorSpace.genericGrayGamma2_2)) else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
        // ImageDrawing U7–U8: the public context drawing path supports unit mappings.
        // The layer path additionally uses the observed default magnification filter.
        let sx = rect.width / CGFloat(image.width)
        let sy = rect.height / CGFloat(image.height)
        let a = ctm.a * sx, b = ctm.b * sx
        let c = ctm.c * sy, d = ctm.d * sy
        let origin = rect.origin.applying(ctm)
        let unitMapping = ((abs(a) == 1 && b == 0 && c == 0 && abs(d) == 1) ||
                           (a == 0 && abs(b) == 1 && abs(c) == 1 && d == 0)) &&
            origin.x.isFinite && origin.y.isFinite &&
            origin.x == origin.x.rounded() && origin.y == origin.y.rounded()
        guard allowScaling || unitMapping else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
        // LayerContents U22: `.none` takes one source pixel; the other observed
        // qualities, `.default` and `.high`, filter alike.
        let nearestOnly = allowScaling && state.quality == .none
        // A source map scales parts on its own, whatever the mapping of the whole.
        if allowScaling && (sourceMap != nil || !unitMapping) && (state.quality == .low || state.quality == .medium) {
            nashiUnimplemented("CGContext.interpolationQuality")
        }
        let horizontalScale = (a * a + b * b).squareRoot()
        let verticalScale = (c * c + d * d).squareRoot()
        // A reduction at `.none` is not observed. With a source map each part has its own scale.
        func reduces(_ scale: CGFloat) -> Bool { scale < 1 - 1e-9 }
        if nearestOnly && sourceMap == nil && (reduces(horizontalScale) || reduces(verticalScale)) {
            nashiUnimplemented("CGContext.interpolationQuality")
        }
        let reduceX = allowScaling && image.shouldInterpolate && horizontalScale < 1
        let reduceY = allowScaling && image.shouldInterpolate && verticalScale < 1
        // Q13 and ImageDrawing U9: whole-factor noninterpolating reductions
        // choose the source pixel at the mapped center on aligned device axes.
        func wholeReduction(_ scale: CGFloat, aligned: Bool) -> Bool {
            guard allowScaling, !image.shouldInterpolate, scale > 0, scale < 1,
                  aligned else { return false }
            let factor = 1 / scale
            return factor.isFinite && factor == factor.rounded()
        }
        let aligned = origin.x == origin.x.rounded() && origin.y == origin.y.rounded()
        let nearestX = wholeReduction(horizontalScale, aligned: aligned)
        let nearestY = wholeReduction(verticalScale, aligned: aligned)
        let inverse = ctm.inverted()
        let coverage = byTiling ? nil : rasterCoverage(rectangles([rect]).finiteContours, rule: .winding, pathFill: false)
        if byTiling { beginPath() }
        painted = true
        let alphaKind = image.alphaInfo.rawValue
        let first = alphaKind == 2 || alphaKind == 4 || alphaKind == 6
        let sourceBits = image.bitsPerComponent
        let sampleBytes = sourceBits / 8
        let components = image.bitsPerPixel / sourceBits
        let little16 = image.bitmapInfo.rawValue & 0x7000 == 4096
        let little32 = image.bitmapInfo.rawValue & 0x7000 == 8192 && image.bitsPerPixel == 32
        let premultiplied = alphaKind == 1 || alphaKind == 2
        let halfFloat = image.bitmapInfo.contains(.floatComponents)
        let fromP3 = sampleSpace.name == CGColorSpace.displayP3
        let toP3 = storedColorSpace?.name == CGColorSpace.displayP3
        let converting = halfFloat || fromP3 != toP3
        // A deferred bitmap would have to take the source's range.
        if deferred && (halfFloat || fromP3) { nashiUnimplemented("CGContext.draw(_:in:byTiling:)") }
        let hasAlpha = (1...4).contains(alphaKind)
        let indexedTable = space.colorTable
        guard image.bitsPerPixel == components * sourceBits,
              (space.model != .indexed || (space.baseColorSpace?.model == .rgb && indexedTable != nil)) else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }

        func decodePixel(_ x: Int, _ y: Int) -> SIMD4<Double> {
            let base = y*image.bytesPerRow + x*components*sampleBytes
            func component(_ index: Int) -> Double {
                let index = little32 ? components-1-index : index
                let offset = base + index*sampleBytes
                guard offset >= 0, offset + sampleBytes <= bytes.count else { return 0 }
                imageComponentConversions += 1
                if sourceBits == 8 { return Double(bytes[offset])/255 }
                let high = Int(bytes[offset + (little16 ? 1 : 0)])
                let low = Int(bytes[offset + (little16 ? 0 : 1)])
                if halfFloat { return Double(Float16(bitPattern: UInt16(high * 256 + low))) }
                return Double(high*256+low)/65535
            }
            if isMask { return SIMD4(repeating: 1 - component(0)) }
            let a = hasAlpha ? component(first ? 0 : components-1) : 1
            let start = first ? 1 : 0
            let rgb: SIMD3<Double>
            if let table = indexedTable {
                let index = Int((component(0)*255).rounded())*3
                guard index+2 < table.count else { return .zero }
                rgb = SIMD3(Double(table[index])/255,
                            Double(table[index+1])/255, Double(table[index+2])/255)
            } else if space.model == .monochrome {
                rgb = SIMD3(repeating: component(start))
            } else {
                rgb = SIMD3(component(start), component(start+1), component(start+2))
            }
            var color = premultiplied ? rgb : rgb * a
            if converting {
                // The premultiplied values convert, then stay within alpha
                // (UIGraphicsImageRenderer memo U33).
                let converted = CGColor.nashiConvertRGB([color.x, color.y, color.z], fromP3: fromP3, toP3: toP3)
                color = SIMD3(min(a, max(0, converted[0])), min(a, max(0, converted[1])),
                              min(a, max(0, converted[2])))
            }
            return SIMD4(color.x, color.y, color.z, a)
        }

        // Reduction filters revisit source pixels for overlapping taps. Decode
        // once per draw, keeping the same premultiplied Double samples.
        let decoded: [SIMD4<Double>]
        if reduceX || reduceY || sourceMap != nil {
            decoded = Array(unsafeUninitializedCapacity: image.width * image.height) { buffer, count in
                for y in 0..<image.height {
                    for x in 0..<image.width {
                        buffer.baseAddress!.advanced(by: y * image.width + x).initialize(to: decodePixel(x, y))
                    }
                }
                count = buffer.count
            }
        } else {
            decoded = []
        }
        func sample(_ x: Int, _ y: Int) -> SIMD4<Double> {
            if decoded.isEmpty { return decodePixel(x, y) }
            return decoded[y * image.width + x]
        }

        // LayerContents U22 observes the whole phase staircase in a magnified
        // black/white edge. UIImageView Q13 confirms it at fractional scale,
        // independently of the image's shouldInterpolate flag.
        let phaseWeights: [CGFloat] = [0, 15, 31, 63, 127]
        func phaseWeight(_ fraction: CGFloat) -> CGFloat {
            let lowerHalf = min(fraction, 1 - fraction)
            let index = Int((lowerHalf * 8).rounded())
            let weight = phaseWeights[index] / 255
            return fraction > 0.5 ? 1 - weight : weight
        }

        func filteredSample(_ horizontal: ImageAxisFilter, _ vertical: ImageAxisFilter) -> SIMD4<Double> {
            let wx = nearestX ? horizontal.nearest : horizontal.phase
            let wy = nearestY ? vertical.nearest : vertical.phase
            let tl = sample(horizontal.left, vertical.left), tr = sample(horizontal.right, vertical.left)
            let bl = sample(horizontal.left, vertical.right), br = sample(horizontal.right, vertical.right)
            var result = SIMD4<Double>.zero
            for channel in 0..<4 {
                let upper = tl[channel] * Double(wx.0) + tr[channel] * Double(wx.1)
                let lower = bl[channel] * Double(wx.0) + br[channel] * Double(wx.1)
                result[channel] = upper * Double(wy.0) + lower * Double(wy.1)
            }
            return result
        }

        // UIImageView Q13: the reduction impulse traces closely follow a
        // normalized two-lobe windowed sinc, with endpoint-aligned centers.
        func sinc(_ value: CGFloat) -> CGFloat {
            if value == 0 { return 1 }
            let angle = value * .pi
            return CGFloat(sin(Double(angle))) / angle
        }

        func axisWeights(_ axis: LayerImageAxisSample, reducing: Bool, mapped: Bool,
                         into filter: inout ImageAxisFilter) {
            imageWeightComputations += 1
            let coordinate = axis.coordinate, count = axis.count, deviceScale = axis.deviceScale
            filter.offset = axis.offset
            filter.coefficients.removeAll(keepingCapacity: true)
            if !reducing {
                let center = coordinate - 0.5
                let index = Int(floor(center))
                let fraction = center - CGFloat(index)
                filter.left = max(0, min(count - 1, index))
                filter.right = max(0, min(count - 1, index + 1))
                let phase = phaseWeight(fraction)
                let nearest = fraction.rounded()
                filter.phase = (1 - phase, phase)
                filter.nearest = (1 - nearest, nearest)
                filter.useNearestWhenAligned = mapped && wholeReduction(deviceScale, aligned: true)
                return
            }
            let extent = CGFloat(count) * deviceScale
            // UIImageView Q47: an axis of one destination pixel averages its whole source.
            if !mapped && abs(extent - 1) <= 8 * CGFloat(1).ulp {
                for source in 0..<count { filter.coefficients.append((source, 1 / CGFloat(count))) }
                return
            }
            guard extent.isFinite, extent >= 2, count <= Int.max / 4 else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            let scale = CGFloat(count - 1) / (extent - 1)
            let center = (coordinate * deviceScale - 0.5) * scale
            let radius = 2 * scale
            guard radius.isFinite, radius <= CGFloat(Int.max / 4) else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            let first = Int(ceil(center - radius))
            let last = Int(floor(center + radius))
            var total: CGFloat = 0
            for source in first...last {
                let t = (CGFloat(source) - center) / scale
                let weight = (sinc(t) * sinc(t / 2) * 256).rounded(.down) / 256
                filter.coefficients.append((max(0, min(count - 1, source)), weight))
                total += weight
            }
            guard total.isFinite, total > 0 else { nashiUnimplemented("CALayer.render(in:)") }
            // Q13's signed impulse rows support fixed-point normalization with
            // the rounding remainder assigned to the largest coefficient.
            let normalization = (total * 16).rounded(.up) / 16
            var peak = 0
            var sum: CGFloat = 0
            for index in filter.coefficients.indices {
                filter.coefficients[index].1 = (filter.coefficients[index].1 * 255 / normalization).rounded()
                sum += filter.coefficients[index].1
                if filter.coefficients[index].1 >= filter.coefficients[peak].1 { peak = index }
            }
            filter.coefficients[peak].1 += 255 - sum
            for index in filter.coefficients.indices { filter.coefficients[index].1 /= 255 }
        }

        func weightedSample(_ horizontal: ImageAxisFilter, _ vertical: ImageAxisFilter,
                            aligned: Bool) -> SIMD4<Double> {
            var result = SIMD4<Double>.zero
            for row in 0..<vertical.count {
                let (iy, wy) = vertical.tap(row, aligned: aligned)
                for column in 0..<horizontal.count {
                    let (ix, wx) = horizontal.tap(column, aligned: aligned)
                    let rgba = sample(horizontal.offset + ix, vertical.offset + iy)
                    let weight = Double(wx * wy)
                    result += rgba * weight
                }
            }
            let alpha = Self.clamp(CGFloat(result[3]))
            for channel in 0..<3 { result[channel] = Double(min(alpha, Self.clamp(CGFloat(result[channel])))) }
            result[3] = Double(alpha)
            return result
        }

        // An axis-aligned inverse (including swapped axes) makes each source
        // coordinate depend on just one device axis. Lazily fill the caches so
        // clipped-out coordinates do not evaluate the filter at all.
        let directAxes = inverse.b == 0 && inverse.c == 0
        let swappedAxes = inverse.a == 0 && inverse.d == 0
        let cacheAxes = directAxes || swappedAxes
        let filtered = sourceMap != nil || reduceX || reduceY || (allowScaling && !unitMapping)
        var horizontalFilters = [ImageAxisFilter?](repeating: nil, count: filtered && cacheAxes ? (directAxes ? pixelWidth : pixelHeight) : 0)
        var verticalFilters = [ImageAxisFilter?](repeating: nil, count: filtered && cacheAxes ? (directAxes ? pixelHeight : pixelWidth) : 0)
        var horizontalScratch = ImageAxisFilter()
        var verticalScratch = ImageAxisFilter()

        func prepare(_ axis: LayerImageAxisSample, reducing: Bool, index: Int,
                     cache: inout [ImageAxisFilter?], scratch: inout ImageAxisFilter) -> ImageAxisFilter {
            if cacheAxes {
                if let filter = cache[index] { return filter }
                var filter = ImageAxisFilter()
                axisWeights(axis, reducing: reducing, mapped: sourceMap != nil, into: &filter)
                cache[index] = filter
                return filter
            }
            axisWeights(axis, reducing: reducing, mapped: sourceMap != nil, into: &scratch)
            return scratch
        }

        let destinationFirst = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let format = drawingLittleEndian
            ? (destinationFirst ? PIXMAN_a8r8g8b8 : PIXMAN_r8g8b8a8)
            : (destinationFirst ? PIXMAN_b8g8r8a8 : PIXMAN_a8b8g8r8)
        guard let destination = pixman_image_create_bits(format, w, h,
                drawingStorage.assumingMemoryBound(to: UInt32.self), stride) else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
        defer { pixman_image_unref(destination) }
        var pixels = [UInt32](repeating: 0, count: pixelWidth)
        var maskPixels = [UInt32](repeating: 0, count: pixelWidth)
        for row in 0..<pixelHeight {
            for column in 0..<pixelWidth {
                let amount = Self.coverageProduct(coverage?[row*pixelWidth+column] ?? 255,
                                                   state.clip?[row*pixelWidth+column] ?? 255)
                maskPixels[column] = UInt32(amount) << 24
                guard amount != 0 else { pixels[column] = 0; continue }
                let point = CGPoint(x: CGFloat(column)+0.5, y: CGFloat(pixelHeight-row)-0.5).applying(inverse)
                var u = (point.x-rect.minX)/rect.width
                var v = (rect.maxY-point.y)/rect.height
                if byTiling { u -= floor(u); v -= floor(v) }
                u = Self.clamp(u); v = Self.clamp(v)
                let x = u*CGFloat(image.width)
                let y = v*CGFloat(image.height)
                let rgba: SIMD4<Double>
                if filtered {
                    let horizontal: LayerImageAxisSample
                    let vertical: LayerImageAxisSample
                    let mappedAligned: Bool
                    if let sourceMap {
                        let mapped = sourceMap(u, v)
                        guard let first = mapped.0, let second = mapped.1 else {
                            pixels[column] = 0
                            maskPixels[column] = 0
                            continue
                        }
                        (horizontal, vertical, mappedAligned) = (first, second, mapped.2)
                    } else {
                        horizontal = LayerImageAxisSample(coordinate: x, offset: 0, count: image.width, deviceScale: horizontalScale)
                        vertical = LayerImageAxisSample(coordinate: y, offset: 0, count: image.height, deviceScale: verticalScale)
                        mappedAligned = false
                    }
                    if nearestOnly {
                        if reduces(horizontal.deviceScale) || reduces(vertical.deviceScale) {
                            nashiUnimplemented("CGContext.interpolationQuality")
                        }
                        // A boundary between two pixels takes the lower one (U21).
                        func index(_ axis: LayerImageAxisSample, limit: Int) -> Int {
                            let position = CGFloat(axis.offset) + axis.coordinate
                            return max(0, min(limit - 1, Int((position - 1e-7).rounded(.up)) - 1))
                        }
                        rgba = sample(index(horizontal, limit: image.width), index(vertical, limit: image.height))
                    } else {
                    let horizontalFilter = prepare(horizontal,
                        reducing: image.shouldInterpolate && horizontal.deviceScale < 1,
                        index: directAxes ? column : row, cache: &horizontalFilters, scratch: &horizontalScratch)
                    let verticalFilter = prepare(vertical,
                        reducing: image.shouldInterpolate && vertical.deviceScale < 1,
                        index: directAxes ? row : column, cache: &verticalFilters, scratch: &verticalScratch)
                    if sourceMap != nil || reduceX || reduceY {
                        rgba = weightedSample(horizontalFilter, verticalFilter, aligned: mappedAligned)
                    } else {
                        rgba = filteredSample(horizontalFilter, verticalFilter)
                    }
                    }
                } else {
                    rgba = sample(min(image.width-1, Int(x)), min(image.height-1, Int(y)))
                }
                var packed: UInt32 = 0
                for c in 0..<4 {
                    packed |= UInt32((Self.clamp(CGFloat(rgba[c])*state.alpha)*255).rounded()) << (8*c)
                }
                pixels[column] = packed
            }
            pixels.withUnsafeMutableBufferPointer { colors in
                maskPixels.withUnsafeMutableBufferPointer { masks in
                    guard let source = pixman_image_create_bits(PIXMAN_a8b8g8r8, w, 1, colors.baseAddress, w*4),
                          let mask = pixman_image_create_bits(PIXMAN_a8r8g8b8, w, 1, masks.baseAddress, w*4) else {
                        nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
                    }
                    defer { pixman_image_unref(source); pixman_image_unref(mask) }
                    if state.blend == .copy {
                        pixman_image_composite32(PIXMAN_OP_OUT_REVERSE, mask, nil, destination, 0, 0, 0, 0, 0, Int32(row), w, 1)
                        pixman_image_composite32(PIXMAN_OP_ADD, source, mask, destination, 0, 0, 0, 0, 0, Int32(row), w, 1)
                    } else {
                        pixman_image_composite32(PIXMAN_OP_OVER, source, mask, destination, 0, 0, 0, 0, 0, Int32(row), w, 1)
                    }
                }
            }
        }
    }

    private static func coverageProduct(_ a: UInt8, _ b: UInt8) -> UInt8 {
        UInt8(Int(a) * Int(b) / 255)
    }
    private func rasterCoverage(_ shape: PathCore, rule: CGPathFillRule, pathFill: Bool,
                                quantization: PathCore.ScanQuantization? = nil) -> [UInt8] {
        if quantization == nil, let rectangle = shape.rectangularCoverage(width: pixelWidth, height: pixelHeight,
                                                                          pathFill: pathFill, antialias: antialias) {
            return rectangle
        }
        let mask = shape.coverage(width: pixelWidth, height: pixelHeight, rule: rule, quantization: quantization)
        return antialias ? mask : mask.map { $0 == 0 ? 0 : 255 }
    }
    private static func interpolate(_ a: UInt8, _ b: UInt8, _ amount: UInt8) -> UInt8 {
        UInt8((Int(a) * Int(amount) + Int(b) * (255 - Int(amount)) + 127) / 255)
    }
    // LayerRender U8–U9: the measured fill range is one billion device units.
    private static let layerFillLimit: CGFloat = 1_000_000_000
    private static let layerRadiusExtentFactor: CGFloat = 3.05733

    private func layerFillExtentFits(_ rect: CGRect) -> Bool {
        let origin = rect.origin.applying(ctm)
        let x = ctm.a * rect.width, y = ctm.b * rect.width
        let u = ctm.c * rect.height, v = ctm.d * rect.height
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
            let sx = CGFloat(hypot(Double(ctm.a), Double(ctm.b)))
            let sy = CGFloat(hypot(Double(ctm.c), Double(ctm.d)))
            let x = radius * sx * Self.layerRadiusExtentFactor - rect.width * sx
            let y = radius * sy * Self.layerRadiusExtentFactor - rect.height * sy
            guard x <= Self.layerFillLimit && y <= Self.layerFillLimit else { return }
        }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius,
                                              clampingRadii: false, omittingNonfiniteCorners: true).applying(ctm)
        draw(shape, rule: .winding, clear: false)
    }

    package func clipLayerBounds(_ rect: CGRect, radius: CGFloat) {
        beginPath()
        guard finiteTransform, rect.origin.x.isFinite, rect.origin.y.isFinite else { return }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius,
                                              clampingRadii: false, omittingNonfiniteCorners: true).applying(ctm)
        intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding)
    }

    public func fillEllipse(in rect: CGRect) {
        beginPath()
        addEllipse(in: rect)
        fillPath()
    }
    public func saveGState() { stack.append(state) }
    public func restoreGState() { if let saved = stack.popLast() { state = saved } }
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
        guard storedBitsPerComponent == 8 else {
            nashiUnimplemented("CGContext.beginTransparencyLayer(auxiliaryInfo:)")
        }
        let (pixels, overflow) = pixelWidth.multipliedReportingOverflow(by: pixelHeight)
        guard !overflow, pixels <= Int.max / 4, let buffer = calloc(pixels, 4) else {
            nashiUnimplemented("CGContext.beginTransparencyLayer(auxiliaryInfo:)")
        }
        layers.append(TransparencyLayer(storage: buffer))
        saveGState()
        state.alpha = 1
        state.blend = .normal
    }

    public func endTransparencyLayer() {
        guard let layer = layers.popLast() else { return }
        defer { free(layer.storage) }
        restoreGState()
        let source = layer.storage.assumingMemoryBound(to: UInt8.self)
        let destination = drawingStorage.assumingMemoryBound(to: UInt8.self)
        let pixelBytes = drawingPixelBytes
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let order = first ? [3, 0, 1, 2] : [0, 1, 2, 3]
        let channels: [Int]
        if pixelBytes == 4 {
            channels = drawingLittleEndian ? Array(order.reversed()) : order
        } else if drawingAlphaInfo.rawValue == 7 {
            channels = [3]
        } else {
            channels = pixelBytes == 2 ? [0, 3] : [0]
        }
        for row in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let coverage = state.clip?[row * pixelWidth + x] ?? 255
                guard coverage != 0 else { continue }
                let offset = (row * pixelWidth + x) * 4
                let target = row * drawingStride + x * pixelBytes
                let alpha = Int((CGFloat(source[offset + 3]) * state.alpha).rounded())
                let complement = state.blend == .copy ? 255 - Int(coverage) : 255 - alpha
                for (index, channel) in channels.enumerated() {
                    let value = Int((CGFloat(source[offset + channel]) * state.alpha).rounded())
                    let behind = (Int(destination[target + index]) * complement + 127) / 255
                    destination[target + index] = UInt8(clamping: value + behind)
                }
            }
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
    private func intersectClip(_ shape: PathCore, bounds: CGRect, rule: CGPathFillRule, quantization: PathCore.ScanQuantization? = nil) {
        let finiteShape = shape.finiteContours
        var mask = rasterCoverage(finiteShape, rule: rule, pathFill: false, quantization: quantization)
        if let old = state.clip {
            for i in mask.indices { mask[i] = Self.coverageProduct(mask[i], old[i]) }
        }
        state.clip = mask
        state.clipBounds = (state.clipBounds ?? deviceBounds).intersection(bounds)
    }
    public func resetClip() { state.clip = nil; state.clipBounds = nil }
    public func beginPath() { currentPath = PathCore(); pathBounds = .null; unboundedPathRectangles = [] }
    public func move(to point: CGPoint) {
        let p = point.applying(ctm)
        guard p.x.isFinite, p.y.isFinite else { return }
        currentPath.elements.append(.move(p))
        pathBounds = pathBounds.union(CGRect(origin: p, size: .zero))
    }
    public func addLine(to point: CGPoint) {
        guard !isPathEmpty else { return }
        let p = point.applying(ctm)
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
        let device = points.map { $0.applying(ctm) }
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
                sweep = -turn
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
        let device = PathCore(elements: Array(arc.elements.dropFirst(placeholder.count))).applying(ctm)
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
        let applyTransform = ctm != .identity || applyingIdentity
        currentPath.elements += (applyTransform ? path.core.applying(ctm) : path.core).elements
        pathBounds = pathBounds.union(path.bounds(applying: ctm))
        unboundedPathRectangles += applyTransform ? path.unboundedRectangles.map { $0.applying(ctm) } : path.unboundedRectangles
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
        rectangleDescriptor = nil
        exactShapeBounds = nil
        shapeControlBounds = nil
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
    private static func shapeBounds(_ rect: CGRect, transform t: CGAffineTransform) -> CGRect {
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
                                     includingBoundary: true)
    }
    func transfer(to result: CGPath, transform: CGAffineTransform?) {
        result.isStroked = isStroked
        result.core = transform.map { core.applying($0) } ?? core
        result.boundPoints = transform.map { t in boundPoints.map { $0.applying(t) } } ?? boundPoints
        result.unboundedRectangles = transform.map { t in unboundedRectangles.map { $0.applying(t) } } ?? unboundedRectangles
        result.arcEnd = arcEnd.map { p in transform.map { p.applying($0) } ?? p }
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
        guard lhs.isStroked == rhs.isStroked else { return false }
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
        appendElement(.close)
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
        guard startAngle.isFinite, !delta.isInfinite else { return }
        let shape = PathCore.valueArc(center: center, radiusX: radius, radiusY: radius,
                                      start: startAngle, sweep: delta.isNaN ? 0 : delta)
        guard let first = shape.elements.first?.pointList.first else { return }
        appendElement(core.elements.isEmpty ? .move(first.applying(transform)) : .line(first.applying(transform)))
        core.elements += shape.elements.dropFirst().map { $0.applying(transform) }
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
                delta = remainder == 0 && delta > 2 * .pi ? 0 : remainder - 2 * .pi
                start = endAngle - delta
            } else if !clockwise && delta < 0 {
                delta = delta.truncatingRemainder(dividingBy: 2 * .pi)
                if delta < 0 { delta += 2 * .pi }
            }
        }
        addRelativeArc(center: center, radius: radius, startAngle: start, delta: delta, transform: transform)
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

    public static let normal = Self(rawValue: 0)!
    public static let copy = Self(rawValue: 17)!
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
        if deferred && !painted { return blankImage() }
        let bytes = Data(bytes: storage, count: storedBytesPerRow * pixelHeight)
        guard let provider = CGDataProvider(data: bytes) else { return nil }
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
        guard let provider = CGDataProvider(data: Data(count: stride * pixelHeight)) else { return nil }
        return CGImage(width: pixelWidth, height: pixelHeight, bitsPerComponent: 8, bitsPerPixel: pixelBytes * 8,
                       bytesPerRow: stride, space: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!,
                       bitmapInfo: CGBitmapInfo(rawValue: (opaque ? CGImageAlphaInfo.none : .premultipliedLast).rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}

// Internal Swift ABI entry point for UIKit's image renderer.
@_silgen_name("_NashiEnableHierarchyCompositing")
@usableFromInline
internal func nashiEnableHierarchyCompositing(_ context: CGContext) {
    context.nashiHierarchyCompositing = true
}
