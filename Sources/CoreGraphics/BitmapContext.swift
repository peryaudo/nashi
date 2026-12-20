// SPDX-License-Identifier: Apache-2.0

// API declarations from docs/spec/CoreGraphics/BitmapContext.md.
internal import NashiRuntime
internal import CNashiPixman
import Glibc
internal import FoundationEssentials

private enum RectanglePathBuilder { case context, immutable, mutable }

private struct UnboundedRectangle {
    var rect: CGRect
    var transform: CGAffineTransform
    var builder: RectanglePathBuilder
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

package typealias LayerImageSourceMap = (CGFloat, CGFloat) -> (LayerImageAxisSample, LayerImageAxisSample, Bool)

public final class CGContext: Hashable {
    private struct State {
        var shouldAntialias = true
        var transform = CGAffineTransform.identity
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var colorAlpha: CGFloat = 1
        var alpha: CGFloat = 1
        var blend = CGBlendMode.normal
        var clip: [UInt8]?
        var clipBounds: CGRect?
    }

    private struct TransparencyLayer {
        let storage: UnsafeMutableRawPointer
    }

    private var state = State()
    private var allowsAntialiasing = true
    private var antialias: Bool { state.shouldAntialias && allowsAntialiasing }
    private var path = PathCore()
    private var pathBounds = CGRect.null
    private var unboundedPathRectangles: [UnboundedRectangle] = []
    private var stack: [State] = []
    private var layers: [TransparencyLayer] = []
    private let storage: UnsafeMutableRawPointer
    private let ownsStorage: Bool
    public let width: Int
    public let height: Int
    public let bitsPerComponent: Int
    public let bitsPerPixel: Int
    public let bytesPerRow: Int
    public let colorSpace: CGColorSpace?
    public let bitmapInfo: CGBitmapInfo
    public let alphaInfo: CGImageAlphaInfo
    public var interpolationQuality: CGInterpolationQuality {
        get { nashiUnimplemented("CGContext.interpolationQuality") }
        set { nashiUnimplemented("CGContext.interpolationQuality") }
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
        self.width = width
        self.height = height
        self.bitsPerComponent = bitsPerComponent
        bitsPerPixel = pixelBytes * 8
        self.bytesPerRow = stride
        colorSpace = space
        self.bitmapInfo = CGBitmapInfo(rawValue: bitmapInfo)
        alphaInfo = alpha
    }

    deinit {
        for layer in layers { free(layer.storage) }
        if ownsStorage { free(storage) }
    }

    private var drawingStorage: UnsafeMutableRawPointer { layers.last?.storage ?? storage }
    private var drawingStride: Int { layers.isEmpty ? bytesPerRow : width * 4 }
    private var drawingPixelBytes: Int { layers.isEmpty ? bitsPerPixel / 8 : 4 }
    private var drawingAlphaInfo: CGImageAlphaInfo { layers.isEmpty ? alphaInfo : .premultipliedLast }
    private var drawingLittleEndian: Bool { layers.isEmpty && bitmapInfo.rawValue & ~UInt32(31) == 8192 }

    public static func == (lhs: CGContext, rhs: CGContext) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    public var data: UnsafeMutableRawPointer? { storage }
    public var ctm: CGAffineTransform { state.transform }
    private var deviceBounds: CGRect { CGRect(x: 0, y: 0, width: width, height: height) }
    public var boundingBoxOfClipPath: CGRect {
        let bounds = state.clipBounds ?? deviceBounds
        return transformDeterminant == 0 ? bounds : bounds.applying(ctm.inverted())
    }
    public var isPathEmpty: Bool { path.elements.isEmpty }

    private static func clamp(_ value: CGFloat) -> CGFloat {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    public func setFillColor(_ color: CGColor) {
        guard let destination = colorSpace,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let components = converted.components else {
            nashiUnimplemented("CGContext.setFillColor(_:)")
        }
        if destination.model == .monochrome {
            setFillColor(gray: components[0], alpha: converted.alpha)
        } else {
            setFillColor(red: components[0], green: components[1], blue: components[2], alpha: converted.alpha)
        }
    }
    public func setFillColor(gray: CGFloat, alpha: CGFloat) {
        let component = Self.clamp(gray)
        state.red = component
        state.green = component
        state.blue = component
        state.colorAlpha = Self.clamp(alpha)
    }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        state.red = Self.clamp(red)
        state.green = Self.clamp(green)
        state.blue = Self.clamp(blue)
        state.colorAlpha = Self.clamp(alpha)
        if let space = colorSpace, space.model == .monochrome {
            let color = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(),
                                components: [state.red, state.green, state.blue, 1])!
            let gray = color.converted(to: space, intent: .defaultIntent, options: nil)!.components![0]
            state.red = Self.clamp(gray)
            state.green = state.red
            state.blue = state.red
        }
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

    private var finiteTransform: Bool {
        [ctm.a, ctm.b, ctm.c, ctm.d, ctm.tx, ctm.ty].allSatisfy { $0.isFinite }
    }
    private var transformDeterminant: CGFloat { (-ctm.b * ctm.c).addingProduct(ctm.a, ctm.d) }
    private var validTransform: Bool {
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

    private func draw(_ shape: PathCore, rule: CGPathFillRule, clear: Bool, pathFill: Bool = true) {
        guard !shape.elements.isEmpty else { return }
        let coverage = rasterCoverage(shape.finiteContours, rule: rule, pathFill: pathFill)
        guard let w = Int32(exactly: width), let h = Int32(exactly: height),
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
        let alpha = clear ? 0 : state.colorAlpha * state.alpha
        func channel(_ value: CGFloat) -> UInt16 { UInt16((value * alpha * 255).rounded()) * 257 }
        var color = pixman_color_t(red: channel(state.red), green: channel(state.green),
                                  blue: channel(state.blue), alpha: channel(1))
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
        for row in 0..<height {
            let bitmapRow = drawingStorage.advanced(by: row * drawingStride).assumingMemoryBound(to: UInt8.self)
            var start: Int?
            var runCoverage: UInt8 = 0
            for x in 0...width {
                let amount: UInt8 = x < width ? Self.coverageProduct(coverage[row * width + x], state.clip?[row * width + x] ?? 255) : 0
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
        guard validTransform, !rect.isNull, !rect.isInfinite,
              rect.origin.x.isFinite, rect.origin.y.isFinite,
              rect.size.width.isFinite, rect.size.height.isFinite else { return }
        let rect = rect.standardized
        guard !rect.isEmpty else { return }
        guard drawingPixelBytes == 4, let space = image.colorSpace,
              let bytes = image.dataProvider?.data,
              image.decode == nil, !image.bitmapInfo.contains(.floatComponents),
              [CGColorSpaceModel.rgb, .monochrome, .indexed].contains(space.model),
              [8, 16].contains(image.bitsPerComponent),
              let w = Int32(exactly: width), let h = Int32(exactly: height),
              let stride = Int32(exactly: drawingStride),
              width <= 16_384 else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }
        let sampleSpace = space.model == .indexed ? space.baseColorSpace : space
        guard let sampleSpace,
              sampleSpace == CGColorSpaceCreateDeviceRGB() || sampleSpace.name == CGColorSpace.sRGB ||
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
        let horizontalScale = (a * a + b * b).squareRoot()
        let verticalScale = (c * c + d * d).squareRoot()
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
        let alphaKind = image.alphaInfo.rawValue
        let first = alphaKind == 2 || alphaKind == 4 || alphaKind == 6
        let sourceBits = image.bitsPerComponent
        let sampleBytes = sourceBits / 8
        let components = image.bitsPerPixel / sourceBits
        let little16 = image.bitmapInfo.rawValue & 0x7000 == 4096
        let little32 = image.bitmapInfo.rawValue & 0x7000 == 8192 && image.bitsPerPixel == 32
        let premultiplied = alphaKind == 1 || alphaKind == 2
        let hasAlpha = (1...4).contains(alphaKind)
        let indexedTable = space.colorTable
        guard image.bitsPerPixel == components * sourceBits,
              (space.model != .indexed || (space.baseColorSpace?.model == .rgb && indexedTable != nil)) else {
            nashiUnimplemented("CGContext.draw(_:in:byTiling:)")
        }

        func sample(_ x: Int, _ y: Int) -> [CGFloat] {
            let base = y*image.bytesPerRow + x*components*sampleBytes
            func component(_ index: Int) -> CGFloat {
                let index = little32 ? components-1-index : index
                let offset = base + index*sampleBytes
                guard offset >= 0, offset + sampleBytes <= bytes.count else { return 0 }
                if sourceBits == 8 { return CGFloat(bytes[offset])/255 }
                let high = Int(bytes[offset + (little16 ? 1 : 0)])
                let low = Int(bytes[offset + (little16 ? 0 : 1)])
                return CGFloat(high*256+low)/65535
            }
            let a = hasAlpha ? component(first ? 0 : components-1) : 1
            let start = first ? 1 : 0
            let rgb: [CGFloat]
            if let table = indexedTable {
                let index = Int((component(0)*255).rounded())*3
                guard index+2 < table.count else { return [0,0,0,0] }
                rgb = (0..<3).map { CGFloat(table[index+$0])/255 }
            } else if space.model == .monochrome {
                rgb = Array(repeating: component(start), count: 3)
            } else {
                rgb = (0..<3).map { component(start+$0) }
            }
            return rgb.map { premultiplied ? $0 : $0*a } + [a]
        }

        // LayerContents U22 observes the whole phase staircase in a magnified
        // black/white edge. UIImageView Q13 confirms it at fractional scale,
        // independently of the image's shouldInterpolate flag.
        func phaseWeight(_ fraction: CGFloat) -> CGFloat {
            let lowerHalf = min(fraction, 1 - fraction)
            let weights: [CGFloat] = [0, 15, 31, 63, 127]
            let index = Int((lowerHalf * 8).rounded())
            let weight = weights[index] / 255
            return fraction > 0.5 ? 1 - weight : weight
        }

        func filteredSample(_ x: CGFloat, _ y: CGFloat) -> [CGFloat] {
            let sx = x - 0.5, sy = y - 0.5
            let ix = Int(floor(sx)), iy = Int(floor(sy))
            let fx = sx - CGFloat(ix), fy = sy - CGFloat(iy)
            let wx = nearestX ? fx.rounded() : phaseWeight(fx)
            let wy = nearestY ? fy.rounded() : phaseWeight(fy)
            let left = max(0, min(image.width - 1, ix))
            let right = max(0, min(image.width - 1, ix + 1))
            let top = max(0, min(image.height - 1, iy))
            let bottom = max(0, min(image.height - 1, iy + 1))
            let tl = sample(left, top), tr = sample(right, top)
            let bl = sample(left, bottom), br = sample(right, bottom)
            return (0..<4).map { channel in
                let upper = tl[channel] * (1 - wx) + tr[channel] * wx
                let lower = bl[channel] * (1 - wx) + br[channel] * wx
                return upper * (1 - wy) + lower * wy
            }
        }

        // UIImageView Q13: the reduction impulse traces closely follow a
        // normalized two-lobe windowed sinc, with endpoint-aligned centers.
        func sinc(_ value: CGFloat) -> CGFloat {
            if value == 0 { return 1 }
            let angle = value * .pi
            return CGFloat(sin(Double(angle))) / angle
        }

        func axisWeights(_ coordinate: CGFloat, count: Int, deviceScale: CGFloat,
                         reducing: Bool, nearest: Bool = false) -> [(index: Int, weight: CGFloat)] {
            if !reducing {
                let center = coordinate - 0.5
                let index = Int(floor(center))
                let fraction = center - CGFloat(index)
                let weight = nearest ? fraction.rounded() : phaseWeight(fraction)
                return [(max(0, min(count - 1, index)), 1 - weight),
                        (max(0, min(count - 1, index + 1)), weight)]
            }
            let extent = CGFloat(count) * deviceScale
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
            var weights: [(Int, CGFloat)] = []
            var total: CGFloat = 0
            for source in first...last {
                let t = (CGFloat(source) - center) / scale
                let weight = (sinc(t) * sinc(t / 2) * 256).rounded(.down) / 256
                weights.append((max(0, min(count - 1, source)), weight))
                total += weight
            }
            guard total.isFinite, total > 0 else { nashiUnimplemented("CALayer.render(in:)") }
            // Q13's signed impulse rows support fixed-point normalization with
            // the rounding remainder assigned to the largest coefficient.
            let normalization = (total * 16).rounded(.up) / 16
            var coefficients = weights.map { ($0.0, ($0.1 * 255 / normalization).rounded()) }
            let remainder = 255 - coefficients.reduce(CGFloat.zero) { $0 + $1.1 }
            var peak = 0
            for index in coefficients.indices where coefficients[index].1 >= coefficients[peak].1 {
                peak = index
            }
            coefficients[peak].1 += remainder
            return coefficients.map { ($0.0, $0.1 / 255) }
        }

        func weightedSample(_ horizontal: [(Int, CGFloat)], _ vertical: [(Int, CGFloat)],
                            offsetX: Int, offsetY: Int) -> [CGFloat] {
            var result = [CGFloat](repeating: 0, count: 4)
            for (iy, wy) in vertical {
                for (ix, wx) in horizontal {
                    let rgba = sample(offsetX + ix, offsetY + iy)
                    let weight = wx * wy
                    for channel in 0..<4 { result[channel] += rgba[channel] * weight }
                }
            }
            let alpha = Self.clamp(result[3])
            return result.prefix(3).map { min(alpha, Self.clamp($0)) } + [alpha]
        }

        func reducedSample(_ x: CGFloat, _ y: CGFloat) -> [CGFloat] {
            let horizontal = axisWeights(x, count: image.width, deviceScale: horizontalScale, reducing: reduceX)
            let vertical = axisWeights(y, count: image.height, deviceScale: verticalScale, reducing: reduceY)
            return weightedSample(horizontal, vertical, offsetX: 0, offsetY: 0)
        }

        func mappedSample(_ x: LayerImageAxisSample, _ y: LayerImageAxisSample, aligned: Bool) -> [CGFloat] {
            func weights(_ axis: LayerImageAxisSample) -> [(Int, CGFloat)] {
                axisWeights(axis.coordinate, count: axis.count, deviceScale: axis.deviceScale,
                            reducing: image.shouldInterpolate && axis.deviceScale < 1,
                            nearest: wholeReduction(axis.deviceScale, aligned: aligned))
            }
            return weightedSample(weights(x), weights(y), offsetX: x.offset, offsetY: y.offset)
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
        var pixels = [UInt32](repeating: 0, count: width)
        var maskPixels = [UInt32](repeating: 0, count: width)
        for row in 0..<height {
            for column in 0..<width {
                let amount = Self.coverageProduct(coverage?[row*width+column] ?? 255,
                                                   state.clip?[row*width+column] ?? 255)
                maskPixels[column] = UInt32(amount) << 24
                guard amount != 0 else { pixels[column] = 0; continue }
                let point = CGPoint(x: CGFloat(column)+0.5, y: CGFloat(height-row)-0.5).applying(inverse)
                var u = (point.x-rect.minX)/rect.width
                var v = (rect.maxY-point.y)/rect.height
                if byTiling { u -= floor(u); v -= floor(v) }
                u = Self.clamp(u); v = Self.clamp(v)
                let x = u*CGFloat(image.width)
                let y = v*CGFloat(image.height)
                let rgba: [CGFloat]
                if let sourceMap {
                    let (horizontal, vertical, aligned) = sourceMap(u, v)
                    rgba = mappedSample(horizontal, vertical, aligned: aligned)
                } else if reduceX || reduceY {
                    rgba = reducedSample(x, y)
                } else if allowScaling && !unitMapping {
                    rgba = filteredSample(x, y)
                } else {
                    rgba = sample(min(image.width-1, Int(x)), min(image.height-1, Int(y)))
                }
                var packed: UInt32 = 0
                for c in 0..<4 {
                    packed |= UInt32((Self.clamp(rgba[c]*state.alpha)*255).rounded()) << (8*c)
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
        if quantization == nil, let rectangle = shape.rectangularCoverage(width: width, height: height,
                                                                          pathFill: pathFill, antialias: antialias) {
            return rectangle
        }
        let mask = shape.coverage(width: width, height: height, rule: rule, quantization: quantization)
        return antialias ? mask : mask.map { $0 == 0 ? 0 : 255 }
    }
    private static func interpolate(_ a: UInt8, _ b: UInt8, _ amount: UInt8) -> UInt8 {
        UInt8((Int(a) * Int(amount) + Int(b) * (255 - Int(amount)) + 127) / 255)
    }
    // Layer corners retain their radius even when the contour crosses itself.
    package func fillLayerBounds(_ rect: CGRect, radius: CGFloat) {
        beginPath()
        guard validTransform else { return }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius, clampingRadii: false)
        draw(shape.applying(ctm), rule: .winding, clear: false)
    }

    package func clipLayerBounds(_ rect: CGRect, radius: CGFloat) {
        beginPath()
        guard finiteTransform else { return }
        let shape = PathCore.roundedRectangle(rect, radiusX: radius, radiusY: radius, clampingRadii: false).applying(ctm)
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
        let (pixels, overflow) = width.multipliedReportingOverflow(by: height)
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
        for row in 0..<height {
            for x in 0..<width {
                let coverage = state.clip?[row * width + x] ?? 255
                guard coverage != 0 else { continue }
                let offset = (row * width + x) * 4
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
        var shape = path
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
            let first = CGPoint(x: rect.minX, y: rect.minY).applying(transform)
            let second = (horizontal ? CGPoint(x: rect.minX, y: rect.maxY) :
                CGPoint(x: rect.maxX, y: rect.minY)).applying(transform)
            guard [first.x, first.y, second.x, second.y].allSatisfy({ $0.isFinite }) else { continue }
            let axis = horizontal ? CGPoint(x: transform.a, y: transform.b) : CGPoint(x: transform.c, y: transform.d)
            let mutableTransform = entry.builder == .mutable && transform != .identity
            let rectangular = entry.builder == .immutable && transform == .identity
            let edgeBounds = CGRect(x: min(first.x, second.x), y: min(first.y, second.y),
                                    width: abs(first.x - second.x), height: abs(first.y - second.y))
            let reported: CGRect
            if mutableTransform {
                reported = edgeBounds.intersection(deviceBounds)
            } else {
                let minX = axis.x < 0 ? 0 : edgeBounds.minX
                let minY = axis.y < 0 ? 0 : edgeBounds.minY
                let maxX = axis.x != 0 ? CGFloat(width) : edgeBounds.maxX
                let maxY = axis.y != 0 ? CGFloat(height) : edgeBounds.maxY
                reported = maxX >= minX && maxY >= minY
                    ? CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY).intersection(deviceBounds) : .null
            }
            guard !reported.isNull else { continue }
            bounds = bounds.union(reported)
            // The complete identity maps establish an axis-aligned ray for
            // immutable rectangles and a diagonal ray for the other builders.
            // With a nonidentity CTM the observed rays follow device signs;
            // their exact slopes and edge quantization remain unspecified.
            let direction: CGPoint
            if rectangular {
                direction = axis
                if quantization == nil { quantization = .truncate }
            } else {
                direction = mutableTransform ? CGPoint(x: -1, y: -1) :
                    CGPoint(x: axis.x > 0 ? 1 : -1, y: axis.y > 0 ? 1 : -1)
                quantization = .fixedPoint
            }
            let distance = 2 * max(abs(first.x), abs(first.y), abs(second.x), abs(second.y), CGFloat(width), CGFloat(height)) + 1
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
    public func beginPath() { path = PathCore(); pathBounds = .null; unboundedPathRectangles = [] }
    public func move(to point: CGPoint) {
        let p = point.applying(ctm)
        guard p.x.isFinite, p.y.isFinite else { return }
        path.elements.append(.move(p))
        pathBounds = pathBounds.union(CGRect(origin: p, size: .zero))
    }
    public func addLine(to point: CGPoint) {
        guard !isPathEmpty else { return }
        let p = point.applying(ctm)
        guard p.x.isFinite, p.y.isFinite else { return }
        path.elements.append(.line(p))
        pathBounds = pathBounds.union(CGRect(origin: p, size: .zero))
    }
    public func addRect(_ rect: CGRect) {
        guard !rect.isNull, ![rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].contains(where: { $0.isNaN }) else { return }
        appendPath(CGPath(rect: rect, transform: nil), builder: .context)
    }
    public func addEllipse(in rect: CGRect) { addPath(CGPath(ellipseIn: rect, transform: nil)) }
    public func addPath(_ path: CGPath) {
        appendPath(path, builder: path is CGMutablePath ? .mutable : .immutable)
    }
    private func appendPath(_ path: CGPath, builder: RectanglePathBuilder) {
        guard finiteTransform else { return }
        self.path.elements += path.core.applying(ctm).elements
        pathBounds = pathBounds.union(path.bounds(applying: ctm))
        unboundedPathRectangles += path.unboundedRectangles.map {
            UnboundedRectangle(rect: $0.rect, transform: $0.transform.concatenating(ctm), builder: builder)
        }
    }
    public func closePath() {
        guard !isPathEmpty, path.elements.last != .close else { return }
        path.elements.append(.close)
    }
    public func fillPath(using rule: CGPathFillRule = .winding) {
        let shape = path
        beginPath()
        draw(shape, rule: rule, clear: false)
    }
}

public class CGPath: Hashable {
    fileprivate var core = PathCore()
    fileprivate var unboundedRectangles: [(rect: CGRect, transform: CGAffineTransform)] = []
    private var boundPoints: [CGPoint] = []
    fileprivate init() {}

    private static func valid(_ rect: CGRect) -> Bool {
        !rect.isNull && [rect.minX, rect.minY, rect.maxX, rect.maxY, rect.width, rect.height].allSatisfy { $0.isFinite }
    }
    fileprivate func append(_ rect: CGRect, transform: CGAffineTransform, shape: (CGRect) -> PathCore) {
        guard Self.valid(rect) else { return }
        guard [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty].allSatisfy({ $0.isFinite }) else { return }
        appendShape(shape(rect), rect: rect, transform: transform)
    }
    private func appendShape(_ shape: PathCore, rect: CGRect, transform: CGAffineTransform) {
        let transformed = shape.applying(transform)
        core.elements += transformed.elements
        guard !transformed.finiteContours.elements.isEmpty else { return }
        // The shape builders retain the defining rectangle for their control
        // bounds, even when its transformed corners lie outside the curve.
        boundPoints += [
            CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)
        ].map { $0.applying(transform) }
    }
    fileprivate func appendRectangle(_ rect: CGRect, transform: CGAffineTransform) {
        appendShape(PathCore.rectangle(rect), rect: rect, transform: transform)
        if rect.origin.x.isFinite, rect.origin.y.isFinite,
           !rect.size.width.isNaN, !rect.size.height.isNaN,
           !rect.size.width.isFinite || !rect.size.height.isFinite {
            unboundedRectangles.append((rect, transform))
        }
    }
    fileprivate func bounds(applying transform: CGAffineTransform) -> CGRect {
        boundPoints.reduce(CGRect.null) { bounds, point in
            bounds.union(CGRect(origin: point.applying(transform), size: .zero))
        }
    }
    public var boundingBox: CGRect { bounds(applying: .identity) }
    public var boundingBoxOfPath: CGRect { core.finiteContours.curveBounds }
    public init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        appendRectangle(rect, transform: transform?.pointee ?? .identity)
    }
    public init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        append(rect, transform: transform?.pointee ?? .identity, shape: PathCore.ellipse)
    }
    public init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                transform: UnsafePointer<CGAffineTransform>?) {
        addRounded(rect, width: cornerWidth, height: cornerHeight, transform: transform?.pointee ?? .identity)
    }

    fileprivate func addRounded(_ rect: CGRect, width: CGFloat, height: CGFloat, transform: CGAffineTransform) {
        append(rect, transform: transform) {
            PathCore.roundedRectangle($0, radiusX: width, radiusY: height, allowingNonfiniteRadii: true)
        }
    }

    public static func == (lhs: CGPath, rhs: CGPath) -> Bool {
        lhs === rhs || lhs.core.elements == rhs.core.elements
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(core.elements) }
}

public final class CGMutablePath: CGPath {
    public override init() { super.init() }
    public func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        appendRectangle(rect, transform: transform)
    }
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        append(rect, transform: transform, shape: PathCore.ellipse)
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                               transform: CGAffineTransform = .identity) {
        // The mutable builder clamps an unordered radius to the half extent.
        addRounded(rect, width: cornerWidth.isNaN ? rect.width / 2 : cornerWidth,
                   height: cornerHeight.isNaN ? rect.height / 2 : cornerHeight, transform: transform)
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
        let bytes = Data(bytes: storage, count: bytesPerRow * height)
        guard let provider = CGDataProvider(data: bytes) else { return nil }
        if alphaInfo == .alphaOnly {
            return [CGFloat(1), 0].withUnsafeBufferPointer {
                CGImage(maskWidth: width, height: height, bitsPerComponent: bitsPerComponent,
                        bitsPerPixel: bitsPerPixel, bytesPerRow: bytesPerRow, provider: provider,
                        decode: $0.baseAddress, shouldInterpolate: true)
            }
        }
        guard let colorSpace else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: bitsPerComponent,
                       bitsPerPixel: bitsPerPixel, bytesPerRow: bytesPerRow, space: colorSpace,
                       bitmapInfo: bitmapInfo, provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
    }
}
