// SPDX-License-Identifier: Apache-2.0

// Drawing images into a bitmap context, from docs/spec/CoreGraphics/ImageDrawing.md.
internal import NashiRuntime
internal import CNashiPixman
import Glibc
internal import FoundationEssentials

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

// U1: the raw domain is open.
extension CGInterpolationQuality: RawRepresentable {
    public init?(rawValue: Int32) { self = unsafeBitCast(rawValue, to: Self.self) }
}

private struct ImageAxisFilter {
    var offset = 0
    var left = 0
    var right = 0
    var phase: (CGFloat, CGFloat) = (1, 0)
    var nearest: (CGFloat, CGFloat) = (1, 0)
    var useNearestWhenAligned = false
    var coefficients: [(Int, CGFloat)] = []

    var count: Int { coefficients.isEmpty ? 2 : coefficients.count }

    // The source indices the taps read, which never fall from one tap to the next.
    var reach: ClosedRange<Int> {
        guard let first = coefficients.first, let last = coefficients.last else { return left...right }
        return first.0...last.0
    }

    func tap(_ index: Int, aligned: Bool) -> (Int, CGFloat) {
        if !coefficients.isEmpty { return coefficients[index] }
        let weights = aligned && useNearestWhenAligned ? nearest : phase
        return index == 0 ? (left, weights.0) : (right, weights.1)
    }
}

// The samples of an image as premultiplied RGBA in 0...1. An image mask takes
// the paint color given for it (U28).
struct ImagePixels {
    let image: CGImage
    private let bytes: Data
    private let stride: Int
    private let bitOffset: Int
    private let paint: SIMD4<Double>
    private let components: Int
    private let colorants: Int
    private let little: Bool
    private let table: [UInt8]?
    private let decode: [(Double, Double)]?
    private let halfFloat: Bool
    private let colorimetry: Colorimetry
    private let target: Colorimetry
    // Decided once: `pixel` asks it for every sample.
    private let converts: Bool
    // A half-float source, or one with wider primaries, can hold colors outside sRGB.
    var hasWideRange: Bool { halfFloat || [.displayP3, .itur2020].contains(colorimetry.primaries) }

    // nil for a layout, color space or decode array that is not implemented.
    // Without a target the samples stay in the image's own space.
    init?(_ image: CGImage, paint: SIMD4<Double>, target: Colorimetry? = nil) {
        self.image = image
        halfFloat = image.bitmapInfo.contains(.floatComponents) && image.bitsPerComponent == 16
        self.paint = paint
        let cropped = image.croppedBits
        guard let bytes = (cropped?.provider ?? image.dataProvider)?.nashiBytes else { return nil }
        self.bytes = bytes
        stride = cropped?.stride ?? image.bytesPerRow
        bitOffset = cropped?.offset ?? 0

        var table: [UInt8]?
        var colorimetry = Colorimetry()
        if let space = image.colorSpace {
            guard let sampleSpace = space.model == .indexed ? space.baseColorSpace : space,
                  sampleSpace == CGColorSpaceCreateDeviceRGB() || sampleSpace.name == CGColorSpace.sRGB ||
                  sampleSpace.name == CGColorSpace.extendedSRGB || sampleSpace.sampleColorimetry != nil ||
                  (space.model != .indexed && (sampleSpace == CGColorSpaceCreateDeviceGray() ||
                   sampleSpace.name == CGColorSpace.genericGrayGamma2_2)) else { return nil }
            if space.model == .indexed {
                guard let entries = space.colorTable, image.decode == nil,
                      image.bitsPerComponent == 8 else { return nil }
                table = entries
            }
            colorants = space.model == .rgb ? 3 : 1
            colorimetry = sampleSpace.sampleColorimetry ?? colorimetry
        } else {
            colorants = 1
        }
        self.table = table
        self.colorimetry = colorimetry
        self.target = target ?? colorimetry
        converts = halfFloat || colorimetry != self.target

        let bits = image.bitsPerComponent
        let order = image.bitmapInfo.rawValue & 0x7000
        let format = image.bitmapInfo.rawValue & 983040
        let float = image.bitmapInfo.contains(.floatComponents)
        let hasAlpha = (1...4).contains(image.alphaInfo.rawValue)
        if format != 0 {
            let packed16 = bits == 5 && image.bitsPerPixel == 16 && (format == 65536 || format == 131072)
            let packed32 = bits == 10 && image.bitsPerPixel == 32 && format == 196608
            guard packed16 && [0, 4096, 12288].contains(order) ||
                  packed32 && [0, 8192, 16384].contains(order), !float, colorants == 3 else { return nil }
            little = order == (packed16 ? 4096 : 8192)
            components = 3
        } else {
            guard image.bitsPerPixel % bits == 0 else { return nil }
            components = image.bitsPerPixel / bits
            switch (bits, float) {
            case (1, false), (2, false), (4, false):
                guard order == 0 else { return nil }
                little = false
            case (8, false):
                guard [0, 12288, 16384].contains(order) || order == 8192 && image.bitsPerPixel == 32 else { return nil }
                little = order == 8192
            case (16, _):
                guard [0, 4096, 12288].contains(order) else { return nil }
                little = order == 4096
            case (32, true):
                guard [0, 8192, 16384].contains(order) else { return nil }
                little = order == 8192
            default:
                return nil
            }
            guard components >= colorants + (hasAlpha ? 1 : 0) else { return nil }
        }

        // U21: a sample at the first bound of a pair is 0 and at the second 1.
        if let values = image.decode {
            var pairs: [(Double, Double)] = []
            for channel in 0..<colorants {
                let lower = Double(values[2 * channel]), upper = Double(values[2 * channel + 1])
                guard lower.isFinite, upper.isFinite, lower != upper else { return nil }
                pairs.append((lower, upper))
            }
            decode = pairs
        } else {
            decode = nil
        }
    }

    var identity: Identity {
        Identity(layout: [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, stride, bitOffset,
                          components, colorants, Int(image.bitmapInfo.rawValue), Int(image.pixelFormatInfo.rawValue)],
                 flags: [image.isMask, image.shouldInterpolate, little, halfFloat, decode != nil],
                 numbers: [paint.x, paint.y, paint.z, paint.w] + (decode?.flatMap { [$0.0, $0.1] } ?? []),
                 table: table, colorimetry: colorimetry, target: target, bytes: bytes)
    }

    func byteRows(gray: Bool) -> ImageByteRows? {
        guard !converts, !image.isMask, table == nil, decode == nil,
              image.bitsPerComponent == 8, image.pixelFormatInfo == .packed,
              image.colorSpace?.model == (gray ? .monochrome : .rgb),
              bitOffset >= 0, bitOffset % 8 == 0, image.width > 0, image.height > 0 else { return nil }
        let (length, overflow) = image.width.multipliedReportingOverflow(by: components)
        let start = bitOffset / 8
        guard !overflow, stride >= length, length <= bytes.count - start,
              image.height - 1 <= (bytes.count - start - length) / stride else { return nil }
        let kind = image.alphaInfo.rawValue
        let first = kind == 2 || kind == 4 || kind == 6
        func offset(_ index: Int) -> Int { little ? components - 1 - index : index }
        let red = first ? 1 : 0
        return ImageByteRows(bytes: bytes, start: start, stride: stride, components: components,
                             red: offset(red), green: offset(gray ? red : red + 1),
                             blue: offset(gray ? red : red + 2),
                             alpha: (1...4).contains(kind) ? offset(first ? 0 : components - 1) : nil,
                             straight: kind == 3 || kind == 4)
    }

    /// Copies an already-premultiplied image into RGBA rows without filtering or blending.
    func copyRGBA(to destination: UnsafeMutableRawPointer, rowBytes: Int) -> Bool {
        guard !converts, !image.isMask, table == nil, decode == nil, colorants == 3, components == 4,
              image.bitsPerComponent == 8, image.bitsPerPixel == 32, image.pixelFormatInfo == .packed,
              image.croppedBits == nil, image.dataProvider?.hasFixedBytes == true else { return false }
        let blueFirst = little && image.alphaInfo == .premultipliedFirst
        guard blueFirst || !little && image.alphaInfo == .premultipliedLast else { return false }
        let width = image.width, height = image.height
        let lineBytes = width * 4
        guard stride >= lineBytes, bytes.count >= lineBytes,
              height - 1 <= (bytes.count - lineBytes) / stride else { return false }
        bytes.withUnsafeBytes { buffer in
            let source = buffer.baseAddress!.assumingMemoryBound(to: UInt8.self)
            for row in 0..<height {
                let from = source + row * stride
                let onto = destination.advanced(by: row * rowBytes)
                if blueFirst {
                    let rgba = onto.assumingMemoryBound(to: UInt8.self)
                    for byte in Swift.stride(from: 0, to: lineBytes, by: 4) {
                        rgba[byte] = from[byte + 2]
                        rgba[byte + 1] = from[byte + 1]
                        rgba[byte + 2] = from[byte]
                        rgba[byte + 3] = from[byte + 3]
                    }
                } else {
                    onto.copyMemory(from: from, byteCount: lineBytes)
                }
            }
        }
        return true
    }

    var hasRGBAWordsLayout: Bool {
        let kind = image.alphaInfo
        return !converts && !image.isMask && table == nil && decode == nil && colorants == 3 && components == 4
            && image.bitsPerComponent == 8 && image.bitsPerPixel == 32 && image.pixelFormatInfo == .packed
            && (little ? kind == .premultipliedFirst : kind == .premultipliedLast || kind == .noneSkipLast)
    }

    /// Premultiplied RGBA words in the image's sample space, with alpha supplied for a skipped byte.
    func words() -> [UInt32]? {
        guard hasRGBAWordsLayout, image.width > 0, image.height > 0, bitOffset % 8 == 0 else { return nil }
        let kind = image.alphaInfo, start = bitOffset / 8
        // Red first in memory, or blue first: the two layouts of bitmaps here.
        let blueFirst = little
        let (width, height) = (image.width, image.height)
        guard start >= 0, stride >= width * 4, bytes.count >= start + (height - 1) * stride + width * 4 else { return nil }
        let opaque: UInt32 = kind == .noneSkipLast ? 0xFF00_0000 : 0
        return bytes.withUnsafeBytes { bytes in
            [UInt32](unsafeUninitializedCapacity: width * height) { words, count in
                if !blueFirst && opaque == 0 {
                    for row in 0..<height {
                        UnsafeMutableRawPointer(words.baseAddress! + row * width)
                            .copyMemory(from: bytes.baseAddress! + start + row * stride, byteCount: width * 4)
                    }
                    count = width * height
                    return
                }
                for row in 0..<height {
                    for column in 0..<width {
                        let value = bytes.loadUnaligned(fromByteOffset: start + row * stride + column * 4, as: UInt32.self)
                        words[row * width + column] = blueFirst
                            ? value & 0xFF00_FF00 | (value & 255) << 16 | (value >> 16) & 255
                            : value | opaque
                    }
                }
                count = width * height
            }
        }
    }

    private static func unit(_ value: Double) -> Double {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    private func byte(_ offset: Int) -> UInt32 {
        offset >= 0 && offset < bytes.count ? UInt32(bytes[offset]) : 0
    }

    private func word(_ offset: Int, _ count: Int) -> UInt32 {
        var value: UInt32 = 0
        for i in 0..<count { value = value << 8 | byte(offset + (little ? count - 1 - i : i)) }
        return value
    }

    // Component `index` of the pixel, in memory order after byte swapping.
    func component(_ x: Int, _ y: Int, _ index: Int) -> Double {
        let bits = image.bitsPerComponent
        let start = y * stride * 8 + bitOffset + x * image.bitsPerPixel
        if bits < 8 {
            let bit = start + index * bits
            let maximum = UInt32(1) << bits - 1
            return Double(byte(bit / 8) >> (8 - bits - bit % 8) & maximum) / Double(maximum)
        }
        if bits == 8 {
            let reversed = little ? components - 1 - index : index
            return Double(byte(start / 8 + reversed)) / 255
        }
        let value = word(start / 8 + index * bits / 8, bits / 8)
        if image.bitmapInfo.contains(.floatComponents) {
            guard bits == 16 else { return Self.unit(Double(Float(bitPattern: value))) }
            // Extended values stay until the color is converted.
            let half = Double(Float16(bitPattern: UInt16(value)))
            return half.isFinite ? half : Self.unit(half)
        }
        return Double(value) / 65535
    }

    func packedColor(_ x: Int, _ y: Int) -> SIMD3<Double> {
        let offset = y * stride + x * image.bitsPerPixel / 8
        let value = word(offset, image.bitsPerPixel / 8)
        func field(_ shift: Int, _ width: Int) -> Double {
            let maximum = UInt32(1) << width - 1
            return Double(value >> shift & maximum) / Double(maximum)
        }
        switch image.pixelFormatInfo {
        case .RGB555: return SIMD3(field(10, 5), field(5, 5), field(0, 5))
        case .RGB565: return SIMD3(field(11, 5), field(5, 6), field(0, 5))
        default:
            // Alpha info says at which end the two unused bits are.
            let low = image.alphaInfo == .noneSkipLast ? 2 : 0
            return SIMD3(field(20 + low, 10), field(10 + low, 10), field(low, 10))
        }
    }

    private func decoded(_ value: Double, _ channel: Int) -> Double {
        guard let pair = decode?[channel] else { return value }
        return Self.unit((value - pair.0) / (pair.1 - pair.0))
    }

    // The second result counts the components read.
    func pixel(_ x: Int, _ y: Int) -> (SIMD4<Double>, Int) {
        if image.isMask {
            return (paint * (1 - decoded(component(x, y, 0), 0)), 1)
        }
        let kind = image.alphaInfo.rawValue
        let hasAlpha = (1...4).contains(kind)
        let first = kind == 2 || kind == 4 || kind == 6
        let premultiplied = kind == 1 || kind == 2
        let alpha = hasAlpha ? Self.unit(component(x, y, first ? 0 : components - 1)) : 1
        let start = first ? 1 : 0
        var reads = hasAlpha ? 1 : 0
        // Premultiplied red, green, blue and alpha that are all zero bytes are transparent black.
        if premultiplied && decode == nil && table == nil && colorants == 3 && image.bitsPerComponent == 8 &&
            image.bitsPerPixel == 32 && image.pixelFormatInfo == .packed {
            let start = y * stride + (bitOffset + x * 32) / 8
            let blank = start >= 0 && start <= bytes.count - 4
                && bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: start, as: UInt32.self) == 0 }
            if blank { return (.zero, reads + 3) }
            // Red, green, blue, alpha bytes of the target's own space are the sample as they stand.
            if kind == 1 && !little && !converts && start >= 0 && start <= bytes.count - 4 {
                let word = bytes.withUnsafeBytes { UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: start, as: UInt32.self)) }
                return (SIMD4(Double(word & 255), Double(word >> 8 & 255), Double(word >> 16 & 255), Double(word >> 24)) / 255,
                        reads + 3)
            }
        }
        var color: SIMD3<Double>
        if image.pixelFormatInfo != .packed {
            color = packedColor(x, y)
            reads += 3
        } else if let table {
            let index = Int((component(x, y, 0) * 255).rounded()) * 3
            reads += 1
            guard index + 2 < table.count else { return (.zero, reads) }
            color = SIMD3(Double(table[index]), Double(table[index + 1]), Double(table[index + 2])) / 255
        } else if colorants == 1 {
            color = SIMD3(repeating: component(x, y, start))
            reads += 1
        } else {
            color = SIMD3(component(x, y, start), component(x, y, start + 1), component(x, y, start + 2))
            reads += 3
        }
        if decode != nil {
            // Decoding applies to the color before premultiplication.
            if premultiplied { color = alpha > 0 ? color / alpha : .zero }
            for channel in 0..<3 {
                color[channel] = decoded(Self.unit(color[channel]), colorants == 1 ? 0 : channel)
            }
            if premultiplied { color *= alpha }
        }
        if !premultiplied { color *= alpha }
        if converts {
            // The premultiplied values convert, then stay within alpha
            // (UIGraphicsImageRenderer memo U33).
            let converted = CGColor.convertRGB([color.x, color.y, color.z], from: colorimetry, to: target)
            color = SIMD3(min(alpha, max(0, converted[0])), min(alpha, max(0, converted[1])),
                          min(alpha, max(0, converted[2])))
        }
        return (SIMD4(color.x, color.y, color.z, alpha), reads)
    }
}

extension CGContext {
    /// Whether `count` bytes of a coverage, from `start` on, are all 255.
    static func isFull(_ coverage: UnsafeBufferPointer<UInt8>, from start: Int, count: Int) -> Bool {
        let bytes = UnsafeRawBufferPointer(coverage)
        var index = start
        while index + 8 <= start + count {
            if bytes.loadUnaligned(fromByteOffset: index, as: UInt64.self) != .max { return false }
            index += 8
        }
        while index < start + count {
            if bytes[index] != 255 { return false }
            index += 1
        }
        return true
    }

    /// The columns and rows of the bitmap that the box of `rect` reaches, a pixel more on each side.
    private func pixelsReached(by rect: CGRect) -> (Range<Int>, Range<Int>) {
        let box = rect.applying(deviceTransform)
        func span(_ low: CGFloat, _ high: CGFloat, _ count: Int) -> Range<Int> {
            guard low.isFinite, high.isFinite else { return 0..<count }
            let first = Int(max(0, min(CGFloat(count), low.rounded(.down) - 1)))
            return first..<max(first, Int(max(0, min(CGFloat(count), high.rounded(.up) + 1))))
        }
        return (span(box.minX, box.maxX, pixelWidth),
                span(CGFloat(pixelHeight) - box.maxY, CGFloat(pixelHeight) - box.minY, pixelHeight))
    }

    public var interpolationQuality: CGInterpolationQuality {
        get { CGInterpolationQuality(rawValue: Int32(state.interpolationQuality))! }
        set {
            state.interpolationQuality = Int8(truncatingIfNeeded: newValue.rawValue)
            resampleImageClip()
        }
    }

    public func draw(_ image: CGImage, in rect: CGRect, byTiling: Bool = false) {
        drawImage(image, in: rect, byTiling: byTiling, forLayer: false)
    }

    // `mapKey` is all that `sourceMap` follows from, by which the samples are kept: without it a mapped
    // image is sampled anew at every draw.
    package func drawLayerImage(_ image: CGImage, in rect: CGRect, mapKey: [CGFloat]? = nil,
                                sourceMap: LayerImageSourceMap? = nil) {
        drawImage(image, in: rect, byTiling: false, forLayer: true, sourceMap: sourceMap, mapKey: mapKey)
    }

    // A draw whose source positions `sourceMap` gives, composited as `draw(_:in:)` is.
    package func drawMappedImage(_ image: CGImage, in rect: CGRect, mapKey: [CGFloat]? = nil,
                                 sourceMap: @escaping LayerImageSourceMap) {
        drawImage(image, in: rect, byTiling: false, forLayer: false, sourceMap: sourceMap, mapKey: mapKey)
    }

    package func drawImage(_ image: CGImage, in rect: CGRect, byTiling: Bool, forLayer: Bool,
                           sourceMap: LayerImageSourceMap? = nil, mapKey: [CGFloat]? = nil,
                           filtersReductions: Bool = true, useUnscaledRows: Bool = true) {
        let paintCost = forLayer ? NashiCostParts.begin(.paintImages) : nil
        defer { NashiCostParts.end(paintCost) }
        let api = forLayer ? "CALayer.render(in:)" : "CGContext.draw(_:in:byTiling:)"
        imageWeightComputations = 0
        imageComponentConversions = 0
        guard validTransform, !rect.isNull, !rect.isInfinite,
              rect.origin.x.isFinite, rect.origin.y.isFinite,
              rect.size.width.isFinite, rect.size.height.isFinite else { return }
        let rect = rect.standardized
        guard !rect.isEmpty else { return }
        let original = image
        let image = image.composedForDrawing(api: api)
        // A layer's source map is in the pixels of the image it was given.
        guard sourceMap == nil || image.width == original.width && image.height == original.height else {
            nashiUnimplemented(api)
        }
        let fill = state.fill
        let alphaState = Double(fill.alpha)
        // LayerContents U29: a layer draws a mask as white with the inverse coverage.
        let paint = forLayer ? SIMD4<Double>(repeating: 1)
            : SIMD4(Double(fill.red) * alphaState, Double(fill.green) * alphaState,
                    Double(fill.blue) * alphaState, alphaState)
        // Layer contents are observed with 8- and 16-bit samples, and 8-bit masks.
        let layerSamples = image.decode == nil &&
            (!image.bitmapInfo.contains(.floatComponents) || image.bitsPerComponent == 16) &&
            (image.isMask ? image.bitsPerComponent == 8 && image.bitsPerPixel == 8
                          : [8, 16].contains(image.bitsPerComponent))
        // Into gray pixels, and under the other modes into a layer on an alpha-only
        // bitmap, images are observed with plain device or sRGB sources only.
        let space = image.colorSpace
        let sampleSpace = space?.model == .indexed ? space?.baseColorSpace : space
        let plainSource = image.decode == nil && !image.bitmapInfo.contains(.floatComponents) &&
            (sampleSpace == CGColorSpaceCreateDeviceRGB() || sampleSpace?.rasterSpaceName == CGColorSpace.sRGB ||
             sampleSpace == CGColorSpaceCreateDeviceGray() || sampleSpace?.name == CGColorSpace.genericGrayGamma2_2)
        // A mask painted in a pattern is not observed.
        guard !(image.isMask && !forLayer && fill.patternSpace != nil),
              drawingPixelBytes == 4 || drawsGray, !forLayer || layerSamples && !drawsGray,
              !drawsGray || plainSource && [8, 16].contains(image.bitsPerComponent),
              let source = ImagePixels(image, paint: paint, target: Colorimetry(
                  primaries: storedColorSpace?.rasterSpaceName == CGColorSpace.displayP3 ? .displayP3 : .sRGB)),
              // A deferred bitmap would have to take the source's range.
              !(deferred && source.hasWideRange),
              let w = Int32(exactly: pixelWidth), let h = Int32(exactly: pixelHeight),
              let stride = Int32(exactly: drawingStride),
              pixelWidth <= 16_384 else {
            // An image whose provider gives nothing draws nothing (ImageSource U65).
            if (image.croppedBits?.provider ?? image.dataProvider)?.data == nil { return }
            if sampleSpace?.hasUnsupportedRGBProfile == true {
                nashiUnimplemented(api + ": unsupported RGB ICC profile")
            }
            nashiUnimplemented(api)
        }
        // An integral, fully covered copy simply replaces the destination samples.
        if !forLayer && !byTiling && sourceMap == nil && !drawsGray
            && drawingPixelBytes == 4 && !drawingLittleEndian && drawingAlphaInfo == .premultipliedLast
            && state.blend == .copy && state.alpha == 1 && state.clip == nil && state.shadow == nil
            && deviceTransform == .identity && rect.width == CGFloat(image.width)
            && rect.height == CGFloat(image.height) && rect.minX >= 0 && rect.minY >= 0
            && rect.maxX <= CGFloat(pixelWidth) && rect.maxY <= CGFloat(pixelHeight),
            let x = Int(exactly: rect.minX), let y = Int(exactly: rect.minY),
            source.copyRGBA(to: drawingStorage + (pixelHeight - y - image.height) * drawingStride + x * 4,
                            rowBytes: drawingStride) {
            painted = true
            return
        }
        // U7: quality none never interpolates. The other qualities share the
        // filters observed for default and high, whatever the image's flag says.
        let interpolates = interpolationQuality != .none
        let sx = rect.width / CGFloat(image.width)
        let sy = rect.height / CGFloat(image.height)
        let a = deviceTransform.a * sx, b = deviceTransform.b * sx
        let c = deviceTransform.c * sy, d = deviceTransform.d * sy
        let origin = rect.origin.applying(deviceTransform)
        let aligned = origin.x == origin.x.rounded() && origin.y == origin.y.rounded()
        let unitMapping = aligned && ((abs(a) == 1 && b == 0 && c == 0 && abs(d) == 1) ||
                                      (a == 0 && abs(b) == 1 && abs(c) == 1 && d == 0))
        // LayerContents U22: a layer at `.low` or `.medium` is observed only unscaled.
        if forLayer && (sourceMap != nil || !unitMapping) &&
            (interpolationQuality == .low || interpolationQuality == .medium) {
            nashiUnimplemented("CGContext.interpolationQuality")
        }
        let horizontalScale = (a * a + b * b).squareRoot()
        let verticalScale = (c * c + d * d).squareRoot()
        // A layer's reduction at `.none` is not observed. With a source map each part has its own scale.
        func reduces(_ scale: CGFloat) -> Bool { scale < 1 - 1e-9 }
        if forLayer && !interpolates && sourceMap == nil && (reduces(horizontalScale) || reduces(verticalScale)) {
            nashiUnimplemented("CGContext.interpolationQuality")
        }
        let filtersReduced = filtersReductions && image.shouldInterpolate
        let reduceX = interpolates && filtersReduced && reduces(horizontalScale)
        let reduceY = interpolates && filtersReduced && reduces(verticalScale)
        // UIImageView Q13: whole-factor reductions of an image that is not to be
        // interpolated choose the source pixel at the mapped center on aligned axes.
        func wholeReduction(_ scale: CGFloat, aligned: Bool) -> Bool {
            guard !image.shouldInterpolate, scale > 0, scale < 1, aligned else { return false }
            let factor = 1 / scale
            return factor.isFinite && factor == factor.rounded()
        }
        let nearestX = wholeReduction(horizontalScale, aligned: aligned)
        let nearestY = wholeReduction(verticalScale, aligned: aligned)
        let inverse = deviceTransform.inverted()
        // A tiled draw fills the clip, whose coverage then applies again
        // (BlendModes/image_tiling_multiply).
        let coverage = byTiling ? tilingCoverage : rasterCoverage(rectangles([rect]).finiteContours, rule: .winding, pathFill: false)
        if byTiling { beginPath() }
        painted = true

        var finishedRows: Set<Int> = []
        if useUnscaledRows && unitMapping && deviceTransform.b == 0 && deviceTransform.c == 0
            && sourceMap == nil && !forLayer && !byTiling && state.blend == .normal && state.alpha == 1
            && state.shadow == nil, let coverage {
            let existingRows = a > 0 && d > 0 && state.clip == nil
                && source.hasRGBAWordsLayout && usesRGBAWordDestination
            if !existingRows, let bytes = source.byteRows(gray: drawsGray) {
                let (_, rows) = pixelsReached(by: rect)
                finishedRows = drawUnscaledRows(bytes, width: image.width, height: image.height,
                                                origin: origin, flipX: a < 0, flipY: d < 0,
                                                rows: rows, coverage: coverage)
                if finishedRows.count == rows.count { return }
            }
        }

        // A draw that scales, turns, tiles or maps its image samples it. The samples of the last such draws
        // on RGBA bytes under the normal mode are kept and laid on again.
        let resamples = !unitMapping || byTiling || sourceMap != nil
        var key: SampledImageKey?
        var sampled: SampledImage?
        if resamples && (sourceMap == nil || mapKey != nil) && drawingPixelBytes == 4 && !drawingLittleEndian
            && (drawingAlphaInfo == .premultipliedLast || drawingAlphaInfo == .noneSkipLast)
            && state.blend == .normal && state.shadow == nil && !(drawsGray && space?.model != .monochrome) {
            let numbers: [CGFloat] = [rect.minX, rect.minY, rect.width, rect.height, deviceTransform.a,
                                      deviceTransform.b, deviceTransform.c, deviceTransform.d, deviceTransform.tx,
                                      deviceTransform.ty, state.alpha] + (mapKey ?? [])
            let box = SampledImage(coverage: coverage, width: pixelWidth, height: pixelHeight)
            let identity = source.identity
            // Rectangle coverage follows from geometry and antialiasing. A tiled draw normally
            // uses the clip itself, but an image mask can give it separate coverage.
            let independentCoverage = byTiling && state.imageClip != nil ? coverage : nil
            if SampledImagesKept.fits(box, source: identity, hasCoverage: independentCoverage != nil,
                                      hasClip: state.clip != nil) {
                let drawn = SampledImageKey(numbers: numbers.map { Double($0).bitPattern },
                                            ways: [pixelWidth, pixelHeight, byTiling ? 1 : 0, forLayer ? 1 : 0,
                                                   filtersReductions ? 1 : 0, Int(state.interpolationQuality),
                                                   antialias ? 1 : 0, box.left, box.top, box.width, box.height],
                                            source: identity,
                                            coverage: independentCoverage.map { box.part(of: $0, rowsOf: pixelWidth) },
                                            clip: state.clip.map { box.part(of: $0, rowsOf: pixelWidth) })
                if let found = SampledImagesKept.image(for: drawn) {
                    lay(found, coverage: coverage)
                    return
                }
                key = drawn
                sampled = box
                sampled!.words = [UInt32](repeating: 0, count: box.width * box.height)
            }
        }
        let scaleCost = forLayer && resamples ? NashiCostParts.begin(.imageScale) : nil
        defer { NashiCostParts.end(scaleCost) }
        if resamples { nashiPaintCounts.add(.images) }
        defer { if let key, let sampled { SampledImagesKept.keep(sampled, for: key) } }

        func decodePixel(_ x: Int, _ y: Int) -> SIMD4<Double> {
            let (value, reads) = source.pixel(x, y)
            imageComponentConversions += reads
            return value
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
        // How many samples that show are above and left of each place, so that a reduction over
        // transparent samples alone, whose sum is transparent, is not taken.
        var shown: [Int32] = []
        let across = image.width + 1
        if !decoded.isEmpty && decoded.count <= Int32.max {
            shown = [Int32](repeating: 0, count: across * (image.height + 1))
            for y in 0..<image.height {
                var row: Int32 = 0
                for x in 0..<image.width {
                    if decoded[y * image.width + x] != .zero { row += 1 }
                    shown[(y + 1) * across + x + 1] = shown[y * across + x + 1] + row
                }
            }
        }
        func isTransparent(under horizontal: ImageAxisFilter, _ vertical: ImageAxisFilter) -> Bool {
            guard !shown.isEmpty else { return false }
            let columns = horizontal.reach, rows = vertical.reach
            let left = horizontal.offset + columns.lowerBound, right = horizontal.offset + columns.upperBound + 1
            let top = vertical.offset + rows.lowerBound, bottom = vertical.offset + rows.upperBound + 1
            return isTransparent(left..<right, top..<bottom)
        }
        func isTransparent(_ columns: Range<Int>, _ rows: Range<Int>) -> Bool {
            shown[rows.upperBound * across + columns.upperBound] - shown[rows.lowerBound * across + columns.upperBound]
                - shown[rows.upperBound * across + columns.lowerBound] + shown[rows.lowerBound * across + columns.lowerBound] == 0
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
                nashiUnimplemented(api)
            }
            let scale = CGFloat(count - 1) / (extent - 1)
            let center = (coordinate * deviceScale - 0.5) * scale
            let radius = 2 * scale
            guard radius.isFinite, radius <= CGFloat(Int.max / 4) else {
                nashiUnimplemented(api)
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
            guard total.isFinite, total > 0 else { nashiUnimplemented(api) }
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
            let columns = horizontal.reach
            let left = horizontal.offset + columns.lowerBound, right = horizontal.offset + columns.upperBound + 1
            // A reduction and a source map have decoded every sample.
            let width = image.width
            decoded.withUnsafeBufferPointer { samples in
                for row in 0..<vertical.count {
                    let (iy, wy) = vertical.tap(row, aligned: aligned)
                    // A row of transparent samples adds nothing.
                    if !shown.isEmpty && isTransparent(left..<right, vertical.offset + iy..<vertical.offset + iy + 1) { continue }
                    let start = (vertical.offset + iy) * width + horizontal.offset
                    for column in 0..<horizontal.count {
                        let (ix, wx) = horizontal.tap(column, aligned: aligned)
                        result += samples[start + ix] * Double(wx * wy)
                    }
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
        let filtered = interpolates && (sourceMap != nil || reduceX || reduceY || !unitMapping)
        // Filtering an image under an unnamed quality is not observed.
        if filtered && ![.default, .low, .medium, .high].contains(interpolationQuality) {
            nashiUnimplemented("CGContext.interpolationQuality")
        }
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

        // NaN and coordinates beyond the image take an edge pixel.
        func nearestIndex(_ coordinate: CGFloat, _ count: Int) -> Int {
            coordinate > 0 ? Int(min(coordinate, CGFloat(count - 1))) : 0
        }

        // The axis samples at a point of the rectangle, or nil outside a mapped image.
        func axes(_ u: CGFloat, _ v: CGFloat) -> (LayerImageAxisSample, LayerImageAxisSample, Bool)? {
            guard let sourceMap else {
                return (LayerImageAxisSample(coordinate: u*CGFloat(image.width), offset: 0, count: image.width, deviceScale: horizontalScale),
                        LayerImageAxisSample(coordinate: v*CGFloat(image.height), offset: 0, count: image.height, deviceScale: verticalScale),
                        false)
            }
            let mapped = sourceMap(u, v)
            guard let horizontal = mapped.0, let vertical = mapped.1 else { return nil }
            return (horizontal, vertical, mapped.2)
        }

        // LayerContents U21: a boundary between two pixels of a layer takes the lower one.
        func lowerIndex(_ axis: LayerImageAxisSample, _ limit: Int) -> Int {
            let position = CGFloat(axis.offset) + axis.coordinate
            return max(0, min(limit - 1, Int((position - 1e-7).rounded(.up)) - 1))
        }

        if state.blend != .normal && state.blend != .copy,
           forLayer || BlendOperation(rawValue: state.blend.rawValue) == nil {
            nashiUnimplemented("CGContext.setBlendMode(_:)")
        }
        if state.shadow != nil {
            castImageShadow(of: image, in: rect, byTiling: byTiling, forLayer: forLayer, sourceMap: sourceMap)
        }
        let mode = blendOperation
        // Gray pixels, and every mode but normal and copy, composite one at a
        // time; the rest go through pixman a row at a time.
        let composesPixels = drawingPixelBytes != 4 || mode != .normal && mode != .copy
        var destination: OpaquePointer?
        if !composesPixels {
            let destinationFirst = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
            let format = drawingLittleEndian
                ? (destinationFirst ? PIXMAN_a8r8g8b8 : PIXMAN_r8g8b8a8)
                : (destinationFirst ? PIXMAN_b8g8r8a8 : PIXMAN_a8b8g8r8)
            guard let created = pixman_image_create_bits(format, w, h,
                    drawingStorage.assumingMemoryBound(to: UInt32.self), stride) else {
                nashiUnimplemented(api)
            }
            destination = created
        }
        defer { if let destination { pixman_image_unref(destination) } }
        let channels = drawingChannels
        let skips = drawingSkipsAlpha
        let applied = skips ? mode.onSkippedAlpha : mode
        // A gray bitmap and its layers hold gray; other images are converted.
        let graySpace = drawsGray && space?.model != .monochrome ? storedColorSpace : nil
        // Under the other modes an image in a layer on an alpha-only bitmap is
        // observed for these layouts, which differ in the components that give
        // its value and alpha (BlendModes/alpha_only_layer_words_ and _orders_).
        let alphaOnlyBlend = storedAlphaInfo == .alphaOnly && composesPixels
        let kind = image.alphaInfo.rawValue
        let byteOrder = image.bitmapInfo.rawValue & 0x7000
        let little32 = byteOrder == CGBitmapInfo.byteOrder32Little.rawValue && image.bitsPerPixel == 32
        let redLast = space?.model == .rgb && kind == 1 && !little32
        let valueChannel = redLast ? 0 : space?.model == .rgb && kind == 2 && little32 ? 2 : 3
        let alphaChannel = redLast && image.bitsPerComponent == 16 ? 0 : 3
        let transparentSource = image.bitsPerComponent == 16 && kind == 2
        var partlyCovered = false
        if alphaOnlyBlend {
            let bigEndian = byteOrder == 0 || byteOrder == CGBitmapInfo.byteOrder32Big.rawValue
            let wordOrder = byteOrder == CGBitmapInfo.byteOrder16Big.rawValue ||
                byteOrder == CGBitmapInfo.byteOrder16Little.rawValue
            let observed: Bool
            switch (space?.model, image.bitsPerComponent) {
            case (.rgb, 8): observed = (0...6).contains(kind) && (bigEndian || little32)
            case (.rgb, 16): observed = [0, 1, 2, 3, 5].contains(kind) && wordOrder
            case (.monochrome, 8): observed = [0, 1, 3].contains(kind) && bigEndian
            default: observed = false
            }
            guard observed, plainSource else { nashiUnimplemented(api) }
            // A single draw of a transparent source leaves the layer as it is;
            // a tiled one composites it.
            if transparentSource && !byTiling { return }
            partlyCovered = (0..<pixelWidth * pixelHeight).contains {
                let amount = Self.coverageProduct(coverage?[$0] ?? 255, state.clip?[$0] ?? 255)
                return amount != 0 && amount != 255
            }
        }
        // An upright image drawn or scaled up over RGBA bytes: the same samples a word at a time.
        if mode == .normal && sourceMap == nil && !reduceX && !reduceY && directAxes && !byTiling
            && state.alpha == 1 && state.blend == .normal && graySpace == nil && usesRGBAWordDestination
            && (!forLayer || filtered || unitMapping), let words = source.words() {
            let (columnsToDraw, rowsToDraw) = pixelsReached(by: rect)
            let firstColumn = columnsToDraw.lowerBound, firstRow = rowsToDraw.lowerBound
            var columns: [(left: Int, right: Int, weights: (Double, Double))] = []
            var rows = columns
            columns.reserveCapacity(columnsToDraw.count)
            rows.reserveCapacity(rowsToDraw.count)
            for column in columnsToDraw {
                let point = CGPoint(x: CGFloat(column)+0.5, y: 0.5).applying(inverse)
                let x = (point.x-rect.minX)*CGFloat(image.width)/rect.width
                guard filtered else {
                    columns.append((nearestIndex(x, image.width), 0, (1, 0)))
                    continue
                }
                let axis = LayerImageAxisSample(coordinate: Self.clamp((point.x-rect.minX)/rect.width)*CGFloat(image.width),
                                                offset: 0, count: image.width, deviceScale: horizontalScale)
                let filter = prepare(axis, reducing: false, index: column, cache: &horizontalFilters, scratch: &horizontalScratch)
                let weights = nearestX ? filter.nearest : filter.phase
                columns.append((filter.left, filter.right, (Double(weights.0), Double(weights.1))))
            }
            for row in rowsToDraw {
                let point = CGPoint(x: 0.5, y: CGFloat(pixelHeight-row)-0.5).applying(inverse)
                let y = (rect.maxY-point.y)*CGFloat(image.height)/rect.height
                guard filtered else {
                    rows.append((nearestIndex(y, image.height), 0, (1, 0)))
                    continue
                }
                let axis = LayerImageAxisSample(coordinate: Self.clamp((rect.maxY-point.y)/rect.height)*CGFloat(image.height),
                                                offset: 0, count: image.height, deviceScale: verticalScale)
                let filter = prepare(axis, reducing: false, index: row, cache: &verticalFilters, scratch: &verticalScratch)
                let weights = nearestY ? filter.nearest : filter.phase
                rows.append((filter.left, filter.right, (Double(weights.0), Double(weights.1))))
            }
            imageComponentConversions += 4 * words.count
            // The arithmetic of the pixel by pixel path, so that no sample differs.
            let units: [Double] = (0..<256).map { Double($0) / 255 }
            func sample(_ index: Int) -> SIMD4<Double> {
                let value = words[index]
                return SIMD4(units[Int(value & 255)], units[Int(value >> 8 & 255)],
                             units[Int(value >> 16 & 255)], units[Int(value >> 24)])
            }
            // The columns from which on a row is the image's own, one pixel for one.
            let straight = !filtered && columns.indices.allSatisfy { columns[$0].left == columns[0].left + $0 }
            var line = [UInt32](repeating: 0, count: pixelWidth)
            var amounts = [UInt32](repeating: 0, count: pixelWidth)
            let clip = state.clip
            for row in rowsToDraw where !finishedRows.contains(row) {
                guard let coverage, let span = Self.reach(of: coverage, row: row, width: pixelWidth) else { continue }
                let reached = span.clamped(to: columnsToDraw)
                guard !reached.isEmpty else { continue }
                let down = rows[row - firstRow]
                let line32 = (drawingStorage + row * drawingStride).assumingMemoryBound(to: UInt32.self)
                if straight && clip == nil,
                   coverage.withUnsafeBufferPointer({ Self.isFull($0, from: row * pixelWidth + reached.lowerBound, count: reached.count) }) {
                    if sampled != nil {
                        for column in reached {
                            sampled![column, row] = words[down.left * image.width + columns[column - firstColumn].left]
                        }
                    }
                    words.withUnsafeBufferPointer {
                        nashiOverRow($0.baseAddress! + down.left * image.width + columns[reached.lowerBound - firstColumn].left, faded: nil,
                                     on: line32 + reached.lowerBound, count: reached.count)
                    }
                    continue
                }
                for column in reached {
                    let index = row*pixelWidth+column
                    let amount = Self.coverageProduct(coverage[index], clip?[index] ?? 255)
                    amounts[column] = UInt32(amount) << 24
                    guard amount != 0 else { continue }
                    let across = columns[column - firstColumn]
                    guard filtered else {
                        line[column] = words[down.left * image.width + across.left]
                        continue
                    }
                    let top = down.left * image.width, bottom = down.right * image.width
                    let upper = sample(top + across.left) * across.weights.0 + sample(top + across.right) * across.weights.1
                    let lower = sample(bottom + across.left) * across.weights.0 + sample(bottom + across.right) * across.weights.1
                    line[column] = nashiPixel((upper * down.weights.0 + lower * down.weights.1) * 255)
                }
                if sampled != nil {
                    for column in reached where amounts[column] != 0 { sampled![column, row] = line[column] }
                }
                line.withUnsafeBufferPointer { line in
                    amounts.withUnsafeBufferPointer { amounts in
                        nashiMaskedRow(line.baseAddress! + reached.lowerBound, amounts: amounts.baseAddress! + reached.lowerBound,
                                       on: line32 + reached.lowerBound, count: reached.count)
                    }
                }
            }
            return
        }
        var pixels = [UInt32](repeating: 0, count: pixelWidth)
        var maskPixels = [UInt32](repeating: 0, count: pixelWidth)
        // A draw that is not tiled covers nothing outside the box of its rectangle.
        let (columns, rows) = byTiling ? (0..<pixelWidth, 0..<pixelHeight) : pixelsReached(by: rect)
        for row in rows where !finishedRows.contains(row) {
            for column in columns {
                let amount = Self.coverageProduct(coverage?[row*pixelWidth+column] ?? 255,
                                                  state.clip?[row*pixelWidth+column] ?? 255)
                maskPixels[column] = UInt32(amount) << 24
                guard amount != 0 else { pixels[column] = 0; continue }
                let point = CGPoint(x: CGFloat(column)+0.5, y: CGFloat(pixelHeight-row)-0.5).applying(inverse)
                var u = (point.x-rect.minX)/rect.width
                var v = (rect.maxY-point.y)/rect.height
                if byTiling { u -= floor(u); v -= floor(v) }
                u = Self.clamp(u); v = Self.clamp(v)
                // Multiply before dividing so that a center on a source pixel
                // boundary stays on it.
                let x = byTiling ? u*CGFloat(image.width)
                    : (point.x-rect.minX)*CGFloat(image.width)/rect.width
                let y = byTiling ? v*CGFloat(image.height)
                    : (rect.maxY-point.y)*CGFloat(image.height)/rect.height
                var rgba: SIMD4<Double>
                if filtered || sourceMap != nil || forLayer && !unitMapping {
                    guard let (horizontal, vertical, mappedAligned) = axes(u, v) else {
                        pixels[column] = 0
                        maskPixels[column] = 0
                        continue
                    }
                    if filtered {
                        let horizontalFilter = prepare(horizontal,
                            reducing: filtersReduced && reduces(horizontal.deviceScale),
                            index: directAxes ? column : row, cache: &horizontalFilters, scratch: &horizontalScratch)
                        let verticalFilter = prepare(vertical,
                            reducing: filtersReduced && reduces(vertical.deviceScale),
                            index: directAxes ? row : column, cache: &verticalFilters, scratch: &verticalScratch)
                        if (sourceMap != nil || reduceX || reduceY) && isTransparent(under: horizontalFilter, verticalFilter) {
                            rgba = .zero
                        } else if sourceMap != nil || reduceX || reduceY {
                            rgba = weightedSample(horizontalFilter, verticalFilter, aligned: mappedAligned)
                        } else {
                            rgba = filteredSample(horizontalFilter, verticalFilter)
                        }
                    } else {
                        if forLayer && (reduces(horizontal.deviceScale) || reduces(vertical.deviceScale)) {
                            nashiUnimplemented("CGContext.interpolationQuality")
                        }
                        rgba = sample(lowerIndex(horizontal, image.width), lowerIndex(vertical, image.height))
                    }
                } else {
                    rgba = sample(nearestIndex(x, image.width), nearestIndex(y, image.height))
                }
                if let graySpace, rgba.w > 0 {
                    let color = CGColor(colorSpace: sampleSpace!, components: [
                        CGFloat(rgba.x / rgba.w), CGFloat(rgba.y / rgba.w), CGFloat(rgba.z / rgba.w), 1])!
                    let gray = Double(color.converted(to: graySpace, intent: .defaultIntent, options: nil)!.components![0])
                    rgba = SIMD4(gray * rgba.w, gray * rgba.w, gray * rgba.w, rgba.w)
                }
                if composesPixels {
                    guard let applied else { continue }
                    var input = BlendPixel.zero
                    for c in 0..<4 { input[c] = Double((Self.clamp(CGFloat(rgba[c])*state.alpha)*255).rounded()) / 255 }
                    composite(at: row * drawingStride + column * drawingPixelBytes, channels: channels,
                              skippedByte: skips ? applied.compositesSkippedByte : nil) {
                        if storedAlphaInfo == .alphaOnly {
                            var result = $0
                            result.w = transparentSource
                                ? mode.compositeAlphaOnly(source: 0, destination: $0.w, coverage: Double(amount) / 255)
                                : mode.compositeAlphaOnlyImage(
                                    value: input[valueChannel], alpha: input[alphaChannel], destination: $0.w,
                                    coverage: Double(amount) / 255, tiled: byTiling, partial: partlyCovered)
                            return result
                        }
                        if composesGrayAlpha(applied) {
                            return BlendOperation.compositeNonseparableGrayAlpha(
                                source: input, destination: $0, coverage: Double(amount) / 255)
                        }
                        if drawsGray && !applied.isNonseparable {
                            if applied == .destinationAtop && bitsPerPixel == 16 && !byTiling {
                                return BlendOperation.compositeWrappedDestinationAtop(
                                    source: input, destination: $0, coverage: amount)
                            }
                            return applied.compositeGray(source: input, destination: $0, coverage: amount,
                                                         hasAlphaByte: storedBitsPerPixel == 16)
                        }
                        return applied.composite(source: input, destination: $0, coverage: Double(amount) / 255, levels: 255)
                    }
                    continue
                }
                var packed: UInt32 = 0
                for c in 0..<4 {
                    packed |= UInt32((Self.clamp(CGFloat(rgba[c])*state.alpha)*255).rounded()) << (8*c)
                }
                pixels[column] = packed
            }
            if sampled != nil {
                for column in 0..<pixelWidth where maskPixels[column] != 0 { sampled![column, row] = pixels[column] }
            }
            guard let destination else { continue }
            pixels.withUnsafeMutableBufferPointer { colors in
                maskPixels.withUnsafeMutableBufferPointer { masks in
                    guard let source = pixman_image_create_bits(PIXMAN_a8b8g8r8, w, 1, colors.baseAddress, w*4),
                          let mask = pixman_image_create_bits(PIXMAN_a8r8g8b8, w, 1, masks.baseAddress, w*4) else {
                        nashiUnimplemented(api)
                    }
                    defer { pixman_image_unref(source); pixman_image_unref(mask) }
                    let first = Int32(columns.lowerBound), count = Int32(columns.count)
                    if state.blend == .copy {
                        pixman_image_composite32(PIXMAN_OP_OUT_REVERSE, mask, nil, destination,
                                                 first, 0, 0, 0, first, Int32(row), count, 1)
                        pixman_image_composite32(PIXMAN_OP_ADD, source, mask, destination,
                                                 first, 0, first, 0, first, Int32(row), count, 1)
                    } else {
                        pixman_image_composite32(PIXMAN_OP_OVER, source, mask, destination,
                                                 first, 0, first, 0, first, Int32(row), count, 1)
                    }
                }
            }
        }
    }
}

extension CGContext {
    private var usesRGBAWordDestination: Bool {
        drawingPixelBytes == 4 && !drawingLittleEndian
            && (drawingAlphaInfo == .premultipliedLast || drawingAlphaInfo == .noneSkipLast)
    }

    /// Lays kept samples on the bitmap, through the coverage and the clip, as the draw that took them did.
    private func lay(_ image: SampledImage, coverage: [UInt8]?) {
        var amounts = [UInt32](repeating: 0, count: image.width)
        let clip = state.clip
        image.words.withUnsafeBufferPointer { words in
            for line in 0..<image.height {
                let row = image.top + line
                let start = row * pixelWidth + image.left
                let samples = words.baseAddress! + line * image.width
                let onto = (drawingStorage + row * drawingStride).assumingMemoryBound(to: UInt32.self) + image.left
                if clip == nil, coverage?.withUnsafeBufferPointer({
                    Self.isFull($0, from: start, count: image.width)
                }) ?? true {
                    nashiOverRow(samples, faded: nil, on: onto, count: image.width)
                    continue
                }
                for column in 0..<image.width {
                    let index = start + column
                    amounts[column] = UInt32(Self.coverageProduct(coverage?[index] ?? 255, clip?[index] ?? 255)) << 24
                }
                amounts.withUnsafeBufferPointer {
                    nashiMaskedRow(samples, amounts: $0.baseAddress!, on: onto, count: image.width)
                }
            }
        }
    }
}
