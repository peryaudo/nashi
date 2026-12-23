// SPDX-License-Identifier: Apache-2.0

// Masking with images, from docs/spec/CoreGraphics/ClipMasks.md.
internal import NashiRuntime
internal import FoundationEssentials

// What masks the samples of an image. The image keeps its own metadata and
// bytes (U28, U49).
enum ImageMaskState {
    // `crop` is where a cropped image starts in a mask that had its size.
    case image(CGImage, crop: (x: Int, y: Int)?)
    case colors([CGFloat])
}

// The clip that masks add to the path clips of a graphics state.
struct ImageClip {
    struct Entry {
        let mask: CGImage
        let rect: CGRect
        let transform: CGAffineTransform
        let antialias: Bool
    }
    // The coverage of the path clips alone.
    var unmasked: [UInt8]?
    var entries: [Entry]
    // The product of the coverages of the entries.
    var coverage: [UInt8]
}

func roundedProduct(_ a: UInt8, _ b: UInt8) -> UInt8 {
    UInt8((Int(a) * Int(b) + 127) / 255)
}

// U29: a row of the coarser grid starts half a row of the finer one early.
private func coarserRow(_ row: Int, of rows: Int, on finer: Int) -> Int {
    min(rows - 1, (2 * row * rows + finer) / (2 * finer))
}

private func byte(_ unit: Double) -> UInt8 {
    UInt8((unit.isNaN ? 0 : min(1, max(0, unit))) * 255 + 0.5)
}

private struct CoveragePlane {
    let width: Int
    let height: Int
    var values: [UInt8]

    init(width: Int, height: Int, api: String, _ value: (Int, Int) -> UInt8) {
        let (count, overflow) = width.multipliedReportingOverflow(by: height)
        guard !overflow else { nashiUnimplemented(api) }
        self.width = width
        self.height = height
        values = [UInt8](repeating: 0, count: count)
        for y in 0..<height {
            for x in 0..<width { values[y * width + x] = value(x, y) }
        }
    }

    // An image mask whose drawing lets through these values.
    func imageMask(interpolate: Bool, api: String) -> CGImage {
        guard let provider = CGDataProvider(bytes: Data(values.map { 255 - $0 })),
              let image = CGImage(maskWidth: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8,
                                  bytesPerRow: width, provider: provider, decode: nil,
                                  shouldInterpolate: interpolate) else { nashiUnimplemented(api) }
        return image
    }
}

// The samples of a gray image or an image mask, as they are stored.
private struct MaskSamples {
    private let pixels: ImagePixels

    init(_ image: CGImage, api: String) {
        // The samples are read the same in every gray space (U25).
        let readable = image.isMask ? image : image.copy(colorSpace: CGColorSpaceCreateDeviceGray())
        guard !image.bitmapInfo.contains(.floatComponents), let readable,
              let pixels = ImagePixels(readable, paint: .zero, toP3: false) else { nashiUnimplemented(api) }
        self.pixels = pixels
    }

    func unit(_ x: Int, _ y: Int) -> Double { pixels.component(x, y, 0) }
}

extension CGImage {
    private var hasAlphaSamples: Bool { [1, 2, 3, 4, 7].contains(alphaInfo.rawValue) }

    package var nashiIsMasked: Bool { maskState != nil }

    public func masking(_ mask: CGImage) -> CGImage? {
        guard !isMask, maskState == nil, mask.maskState == nil,
              mask.isMask || mask.colorSpace?.model == .monochrome && !mask.hasAlphaSamples,
              let result = copy() else { return nil }
        result.maskState = .image(mask, crop: nil)
        return result
    }

    public func copy(maskingColorComponents: [CGFloat]) -> CGImage? {
        let api = "CGImage.copy(maskingColorComponents:)"
        guard !isMask, maskState == nil, !hasAlphaSamples else { return nil }
        let float = bitmapInfo.contains(.floatComponents)
        let model = colorSpace?.model
        // The pairs are observed for these layouts.
        guard model == .monochrome && (!float || bitsPerComponent == 32) ||
                  model == .rgb && (float ? bitsPerComponent == 32 : [5, 8].contains(bitsPerComponent)),
              let components = colorSpace?.numberOfComponents, maskingColorComponents.count >= 2 * components,
              ImagePixels(self, paint: .zero, toP3: false) != nil,
              let result = copy() else { nashiUnimplemented(api) }
        result.maskState = .colors(Array(maskingColorComponents.prefix(2 * components)))
        return result
    }

    // Whether every component of the pixel lies in its range (U39–U46).
    private func isKeyedOut(_ x: Int, _ y: Int, _ ranges: [CGFloat], _ pixels: ImagePixels) -> Bool {
        let float = bitmapInfo.contains(.floatComponents)
        let colorants = ranges.count / 2
        let first = [2, 4, 6].contains(alphaInfo.rawValue) ? 1 : 0
        // U45: under byteOrder32Little the pairs follow the bytes in memory.
        let reversed = colorants == 3 && bitsPerComponent == 8 && byteOrderInfo == .order32Little
        let packed = pixelFormatInfo == .packed ? nil : pixels.packedColor(x, y)
        let maximum = float ? 1 : Double((1 << bitsPerComponent) - 1)
        return (0..<colorants).allSatisfy { pair in
            let channel = reversed ? 2 - pair : pair
            var value = packed?[channel] ?? pixels.component(x, y, first + channel)
            let bounds = decode.map { (Double($0[2 * channel]), Double($0[2 * channel + 1])) } ?? (0, 1)
            value = bounds.0 * maximum + value * maximum * (bounds.1 - bounds.0)
            if packed != nil { value = value.rounded() }
            // U41: 16-bit gray samples meet the bounds in 8-bit units.
            if !float && bitsPerComponent == 16 { value = (value / 257).rounded(.up) }
            var lower = Double(ranges[2 * pair]), upper = Double(ranges[2 * pair + 1])
            if !float {
                lower.round(.towardZero)
                upper.round(.towardZero)
            }
            // U43: a NaN maximum bounds nothing and a NaN minimum admits nothing.
            return value >= lower && !(value > upper)
        }
    }

    // The image that drawing a masked image shows: its premultiplied samples
    // times the coverage, on the finer of the two grids (U29).
    func composedForDrawing(api: String) -> CGImage {
        guard let maskState else { return self }
        // Extended half-float colors would not survive the composition.
        guard !(bitmapInfo.contains(.floatComponents) && bitsPerComponent == 16),
              let space = colorSpace, let sampleSpace = space.model == .indexed ? space.baseColorSpace : space
        else { nashiUnimplemented(api) }
        let gray = sampleSpace.model == .monochrome
        let outputSpace = sampleSpace.name == CGColorSpace.extendedSRGB
            ? CGColorSpace(name: CGColorSpace.sRGB)! : sampleSpace
        guard let pixels = ImagePixels(self, paint: .zero,
                                       toP3: sampleSpace.name == CGColorSpace.displayP3) else {
            nashiUnimplemented(api)
        }
        var outputWidth = width, outputHeight = height
        var coverage: (Int, Int) -> UInt8 = { _, _ in 255 }
        switch maskState {
        case .image(let mask, let crop):
            if crop == nil {
                outputWidth = max(width, mask.width)
                outputHeight = max(height, mask.height)
            }
            let samples = MaskSamples(mask, api: api)
            let pair = mask.decode.map { (Double($0[0]), Double($0[1])) } ?? (0, 1)
            guard pair.0.isFinite, pair.1.isFinite, pair.0 != pair.1 else { nashiUnimplemented(api) }
            let columns = outputWidth, rows = outputHeight, imageRows = height
            coverage = { x, y in
                // U29: when only one side has a single row, only the first row shows.
                if crop == nil && y > 0 && (imageRows == 1) != (mask.height == 1) { return 0 }
                let column = crop.map { x + $0.x } ?? (2 * x + 1) * mask.width / (2 * columns)
                let row = crop.map { y + $0.y } ?? coarserRow(y, of: mask.height, on: rows)
                let value = min(1, max(0, (samples.unit(column, row) - pair.0) / (pair.1 - pair.0)))
                return byte(mask.isMask ? 1 - value : value)
            }
        case .colors(let ranges):
            coverage = { x, y in self.isKeyedOut(x, y, ranges, pixels) ? 0 : 255 }
        }
        // U31: a float source's colors are taken as premultiplied by the coverage.
        let premultiplied = bitmapInfo.contains(.floatComponents)
        guard !premultiplied || !hasAlphaSamples else { nashiUnimplemented(api) }
        let channels = gray ? 2 : 4
        let (row, rowOverflow) = outputWidth.multipliedReportingOverflow(by: channels)
        let (size, sizeOverflow) = row.multipliedReportingOverflow(by: outputHeight)
        guard !rowOverflow, !sizeOverflow else { nashiUnimplemented(api) }
        var bytes = [UInt8](repeating: 0, count: size)
        for y in 0..<outputHeight {
            for x in 0..<outputWidth {
                let amount = coverage(x, y)
                guard amount != 0 else { continue }
                let color = pixels.pixel((2 * x + 1) * width / (2 * outputWidth),
                                         coarserRow(y, of: height, on: outputHeight)).0
                let offset = y * row + x * channels
                for channel in 0..<channels {
                    let isAlpha = channel == channels - 1
                    let sample = byte(color[isAlpha ? 3 : channel])
                    bytes[offset + channel] = premultiplied && !isAlpha
                        ? min(sample, amount) : roundedProduct(sample, amount)
                }
            }
        }
        guard let provider = CGDataProvider(bytes: Data(bytes)),
              let image = CGImage(width: outputWidth, height: outputHeight, bitsPerComponent: 8,
                                  bitsPerPixel: channels * 8, bytesPerRow: row, space: outputSpace,
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: shouldInterpolate,
                                  intent: renderingIntent) else { nashiUnimplemented(api) }
        return image
    }

    // What `clip(to:mask:)` lets through at each sample of the mask, or nil for
    // a mask that leaves the clip as it is.
    fileprivate func clipCoverage(api: String) -> CGImage? {
        let plane: CoveragePlane
        if maskState != nil || hasAlphaSamples {
            // U24 and U26: the alpha decides.
            let image = composedForDrawing(api: api)
            guard let pixels = ImagePixels(image, paint: .zero, toP3: false) else { nashiUnimplemented(api) }
            plane = CoveragePlane(width: image.width, height: image.height, api: api) { byte(pixels.pixel($0, $1).0.w) }
        } else if isMask {
            let samples = MaskSamples(self, api: api)
            let pair = decode.map { (Double($0[0]), Double($0[1])) } ?? (0, 1)
            guard pair.0.isFinite, pair.1.isFinite, pair.0 != pair.1 else { nashiUnimplemented(api) }
            let bits = bitsPerComponent
            plane = CoveragePlane(width: width, height: height, api: api) { x, y in
                let sample = samples.unit(x, y)
                // U3: the recorded middle samples of 2 and 4 bits are not D3's.
                if pair == (0, 1) && (bits == 2 || bits == 4) {
                    let level = Int((sample * Double((1 << bits) - 1)).rounded())
                    if bits == 2 { return [255, 170, 136, 0][level] }
                    return level == 2 ? 238 : byte(1 - sample)
                }
                return byte(1 - min(1, max(0, (sample - pair.0) / (pair.1 - pair.0))))
            }
        } else if colorSpace?.model == .monochrome {
            // U3: a 16-bit gray mask has no effect.
            if bitsPerComponent == 16 && !bitmapInfo.contains(.floatComponents) { return nil }
            let samples = MaskSamples(self, api: api)
            let twoBits = bitsPerComponent == 2
            plane = CoveragePlane(width: width, height: height, api: api) { x, y in
                let sample = samples.unit(x, y)
                return twoBits ? [0, 85, 119, 255][Int((sample * 3).rounded())] : byte(sample)
            }
        } else {
            // U23: an RGB mask counts as its gray.
            guard let space = colorSpace, space.model == .rgb, bitsPerComponent == 8, decode == nil,
                  let pixels = ImagePixels(self, paint: .zero, toP3: space.name == CGColorSpace.displayP3) else {
                nashiUnimplemented(api)
            }
            let gray = CGColorSpaceCreateDeviceGray()
            plane = CoveragePlane(width: width, height: height, api: api) { x, y in
                let rgb = pixels.pixel(x, y).0
                guard let color = CGColor(colorSpace: space, components: [rgb.x, rgb.y, rgb.z, 1].map { CGFloat($0) }),
                      let value = color.converted(to: gray, intent: .defaultIntent, options: nil)?.components?.first
                else { nashiUnimplemented(api) }
                return byte(Double(value))
            }
        }
        return plane.imageMask(interpolate: shouldInterpolate, api: api)
    }
}

extension CGContext {
    public func clip(to rect: CGRect, mask: CGImage) {
        let api = "CGContext.clip(to:mask:)"
        beginPath()
        // U9: a null rectangle leaves the clip as it is.
        guard !rect.isNull, let coverage = mask.clipCoverage(api: api) else { return }
        // U9: an infinite rectangle lets nothing through and keeps the bounds.
        if !rect.isInfinite && [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].allSatisfy(\.isFinite) {
            let shape = rectangles([rect], clippedToViewport: false)
            intersectClipBounds(shape.finiteContours.controlBounds)
        }
        let entry = ImageClip.Entry(mask: coverage, rect: rect, transform: deviceTransform, antialias: antialias)
        var clip = state.imageClip ?? ImageClip(unmasked: state.clip, entries: [],
                                                 coverage: [UInt8](repeating: 255, count: pixelWidth * pixelHeight))
        clip.entries.append(entry)
        multiply(&clip.coverage, by: entry)
        state.imageClip = clip
        applyImageClip()
    }

    // U21: the quality in force at a drawing decides how a mask is scaled.
    func resampleImageClip() {
        guard var clip = state.imageClip else { return }
        clip.coverage = [UInt8](repeating: 255, count: pixelWidth * pixelHeight)
        for entry in clip.entries { multiply(&clip.coverage, by: entry) }
        state.imageClip = clip
        applyImageClip()
    }

    // The clip inside a transparency layer leaves out the masks set before it,
    // which then cover the group once (U20).
    func suspendImageClip() {
        guard let clip = state.imageClip else { return }
        state.clip = clip.unmasked
        state.imageClip = nil
    }

    func maskLayer(_ layer: UnsafeMutableRawPointer) {
        guard let clip = state.imageClip else { return }
        let bytes = layer.assumingMemoryBound(to: UInt8.self)
        for (index, amount) in clip.coverage.enumerated() where amount != 255 {
            for channel in 0..<4 { bytes[index * 4 + channel] = roundedProduct(bytes[index * 4 + channel], amount) }
        }
    }

    // A tiled drawing's coverage, which the clip then covers again
    // (BlendModes/image_tiling_multiply); a mask covers it once (U19).
    var tilingCoverage: [UInt8]? {
        guard let clip = state.imageClip else { return state.clip }
        return clip.unmasked
    }

    // A path clip set while a mask is in force.
    func intersectImageClip(path: [UInt8]) {
        guard var clip = state.imageClip else { return }
        if let old = clip.unmasked {
            clip.unmasked = zip(path, old).map { Self.coverageProduct($0, $1) }
        } else {
            clip.unmasked = path
        }
        state.imageClip = clip
    }

    private func applyImageClip() {
        guard let clip = state.imageClip else { return }
        if let unmasked = clip.unmasked {
            state.clip = zip(clip.coverage, unmasked).map { Self.coverageProduct($0, $1) }
        } else {
            state.clip = clip.coverage
        }
    }

    // A mask is placed and scaled as a drawn image mask is.
    private func multiply(_ coverage: inout [UInt8], by entry: ImageClip.Entry) {
        guard let canvas = CGContext(data: nil, width: pixelWidth, height: pixelHeight, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            nashiUnimplemented("CGContext.clip(to:mask:)")
        }
        canvas.state.transform = entry.transform
        canvas.state.shouldAntialias = entry.antialias
        canvas.state.interpolationQuality = state.interpolationQuality
        canvas.draw(entry.mask, in: entry.rect)
        guard let data = canvas.data else { nashiUnimplemented("CGContext.clip(to:mask:)") }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        for y in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let index = y * pixelWidth + x
                coverage[index] = roundedProduct(coverage[index], bytes[y * canvas.bytesPerRow + x * 4 + 3])
            }
        }
    }
}
