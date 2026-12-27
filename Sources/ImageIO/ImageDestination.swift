// SPDX-License-Identifier: Apache-2.0
// CGImageDestination for PNG and JPEG (docs/spec/ImageIO/ImageDestination.md; U numbers are its observations).
public import CoreGraphics
public import Foundation
internal import CNashiImageCodecs
internal import NashiRuntime

// U1.
public let kCGImageDestinationLossyCompressionQuality: CFString = "kCGImageDestinationLossyCompressionQuality"
public let kCGImageDestinationBackgroundColor: CFString = "kCGImageDestinationBackgroundColor"
public let kCGImageDestinationDateTime: CFString = "kCGImageDestinationDateTime"
public let kCGImageDestinationEmbedThumbnail: CFString = "kCGImageDestinationEmbedThumbnail"
public let kCGImageDestinationImageMaxPixelSize: CFString = "kCGImageDestinationImageMaxPixelSize"
public let kCGImageDestinationOptimizeColorForSharing: CFString = "kCGImageDestinationOptimizeColorForSharing"
public let kCGImageDestinationOrientation: CFString = "kCGImageDestinationOrientation"
public let kCGImagePropertyPNGCompressionFilter: CFString = "kCGImagePropertyPNGCompressionFilter"
public let IMAGEIO_PNG_NO_FILTERS: Int32 = 0
public let IMAGEIO_PNG_FILTER_NONE: Int32 = 0x08
public let IMAGEIO_PNG_FILTER_SUB: Int32 = 0x10
public let IMAGEIO_PNG_FILTER_UP: Int32 = 0x20
public let IMAGEIO_PNG_FILTER_AVG: Int32 = 0x40
public let IMAGEIO_PNG_FILTER_PAETH: Int32 = 0x80

// U2.
private let destinationTypes = [
    "public.jpeg", "public.png", "com.compuserve.gif", "public.tiff", "public.jpeg-2000",
    "com.apple.atx", "org.khronos.ktx", "org.khronos.ktx2", "org.khronos.astc",
    "com.microsoft.dds", "public.heic", "public.heics", "public.avif", "com.microsoft.ico",
    "com.microsoft.bmp", "com.apple.icns", "com.adobe.photoshop-image", "com.adobe.pdf",
    "com.truevision.tga-image", "com.ilm.openexr-image", "public.pbm", "public.pvr",
]

public final class CGImageDestination: Hashable {
    fileprivate enum Output {
        case data(NSMutableData)
        case file(URL)
        case consumer(CGDataConsumer)
        /// A URL that names no file: it finalizes and nothing can be found afterwards (U9).
        case elsewhere
    }
    private let output: Output
    private let jpeg: Bool
    private let declared: Int
    fileprivate struct Entry {
        let image: CGImage
        var properties: [AnyHashable: Any]
        var separateResolution = false
        /// The source's compressed JPEG, when its pixels are to be kept as they are (U17).
        var compressed: Data? = nil
    }
    private var images: [Entry] = []
    fileprivate var writesJPEG: Bool { jpeg }
    private var properties: [AnyHashable: Any] = [:]
    private var loopCount = 0
    private var failed = false
    private var finalized = false

    fileprivate init?(_ output: Output, type: CFString, count: Int, member: String) {
        guard type == "public.png" || type == "public.jpeg" else {
            if destinationTypes.contains(type) { nashiUnimplemented(member) }
            return nil
        }
        jpeg = type == "public.jpeg"
        // U6: JPEG refuses a second image at creation.
        if jpeg && count > 1 { return nil }
        declared = count
        self.output = output
        switch output {
        case .data(let data): data.length = 0
        case .file(let url):
            var directory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.deletingLastPathComponent().path, isDirectory: &directory),
                  directory.boolValue else { return nil }
        case .consumer, .elsewhere: break
        }
    }

    public static func == (lhs: CGImageDestination, rhs: CGImageDestination) -> Bool { lhs === rhs }
    // The value is the object's address, as of a Core Foundation type; hashing feeds it to the hasher (`identity`).
    public var hashValue: Int { Int(bitPattern: Unmanaged.passUnretained(self).toOpaque()) }
    public func hash(into hasher: inout Hasher) { hasher.combine(hashValue) }

    fileprivate func add(_ entry: Entry) {
        guard !finalized else { return }
        // U28: the loop count is the one set before the first image.
        if images.isEmpty, let png = properties[kCGImagePropertyPNGDictionary] as? [AnyHashable: Any],
           let count = wholeNumber(png[kCGImagePropertyAPNGLoopCount]) {
            loopCount = count
        }
        // The pixels are read at finalize (U19).
        images.append(entry)
    }
    fileprivate func fail() {
        if !finalized { failed = true }
    }
    fileprivate func set(_ options: [AnyHashable: Any]?) {
        if !finalized { properties = options ?? [:] }
    }

    fileprivate func finalize() -> Bool {
        // U14: finalizing again fails and empties the data.
        if finalized {
            if case .data(let data) = output { data.length = 0 }
            return false
        }
        finalized = true
        defer { images = [] }
        guard !failed, !images.isEmpty, declared <= 0 || images.count <= declared,
              !(jpeg && images.count > 1), let bytes = encoded() else {
            if case .data(let data) = output { data.length = 0 }
            return false
        }
        switch output {
        case .data(let data):
            data.length = 0
            bytes.withUnsafeBytes { data.append($0.baseAddress!, length: $0.count) }
        case .file(let url):
            do { try Data(bytes).write(to: url) } catch { return false }
        case .consumer(let consumer): return consumer.nashiWrite(bytes)
        case .elsewhere: break
        }
        return true
    }

    private func encoded() -> [UInt8]? {
        let first = images[0]
        if jpeg {
            let metadata = ImageMetadata(first.properties, separateResolution: first.separateResolution)
            if let compressed = first.compressed {
                let exif = ExifImage(width: first.image.width, height: first.image.height,
                                     srgb: isSRGB(first.image.colorSpace))
                return transcodeJPEG(compressed, metadata, first.properties, exif)
            }
            return encodeJPEG(first.image, metadata, first.properties)
        }
        var rasters: [Raster] = []
        for entry in images {
            // U26.
            if let png = entry.properties[kCGImagePropertyPNGDictionary], !(png is [AnyHashable: Any]),
               !(png is NSNull) { return nil }
            guard let pixels = raster(entry.image, entry.properties) else { return nil }
            rasters.append(pixels)
        }
        // U13: images written in different sizes leave only the first.
        let animated = images.count > 1 && rasters.allSatisfy {
            $0.width == rasters[0].width && $0.height == rasters[0].height
        }
        if !animated { return encodePNG(rasters[0], first.properties, animationFrame: false) }
        var frames: [(png: [UInt8], delay: Double)] = []
        for (entry, pixels) in zip(images, rasters) {
            guard let png = encodePNG(pixels, entry.properties, animationFrame: true) else { return nil }
            let dictionary = entry.properties[kCGImagePropertyPNGDictionary] as? [AnyHashable: Any]
            let delay = real(dictionary?[kCGImagePropertyAPNGUnclampedDelayTime])
                ?? real(dictionary?[kCGImagePropertyAPNGDelayTime])
            frames.append((png, delay.flatMap { $0 >= 0 ? $0 : nil } ?? 0.1))
        }
        return animation(frames, loopCount: min(max(loopCount, 0), Int(Int32.max)))
    }
}

public func CGImageDestinationCreateWithData(_ data: CFMutableData, _ type: CFString, _ count: Int,
                                             _ options: CFDictionary?) -> CGImageDestination? {
    CGImageDestination(.data(data as NSMutableData), type: type, count: count, member: "CGImageDestinationCreateWithData")
}
public func CGImageDestinationCreateWithURL(_ url: CFURL, _ type: CFString, _ count: Int,
                                            _ options: CFDictionary?) -> CGImageDestination? {
    CGImageDestination(url.isFileURL ? .file(url) : .elsewhere, type: type, count: count,
                       member: "CGImageDestinationCreateWithURL")
}
public func CGImageDestinationAddImage(_ idst: CGImageDestination, _ image: CGImage, _ properties: CFDictionary?) {
    idst.add(.init(image: image, properties: properties?.propertyValues ?? [:]))
}
public func CGImageDestinationAddImageFromSource(_ idst: CGImageDestination, _ isrc: CGImageSource,
                                                 _ index: Int, _ properties: CFDictionary?) {
    // U16.
    guard let image = CGImageSourceCreateImageAtIndex(isrc, index, nil) else { return idst.fail() }
    let inherited = SourceMetadata(isrc.data)
    let options = properties?.propertyValues ?? [:]
    let fromJPEG = CGImageSourceGetType(isrc) == "public.jpeg" && idst.writesJPEG
    let separate = fromJPEG && inherited.hasTIFFResolution
    let merged = inherited.merged(with: options, separateResolution: separate)
    // U17: a JPEG's pixels are coded anew only for a quality, another size, a thumbnail or other colors.
    let recoded = [kCGImageDestinationLossyCompressionQuality, kCGImageDestinationImageMaxPixelSize]
        .contains { options[$0] is NSNumber }
        || [kCGImageDestinationEmbedThumbnail, kCGImageDestinationOptimizeColorForSharing]
            .contains { options[$0] as? Bool == true }
    idst.add(.init(image: image, properties: merged, separateResolution: separate,
                   compressed: fromJPEG && !recoded ? isrc.data : nil))
}
public func CGImageDestinationSetProperties(_ idst: CGImageDestination, _ properties: CFDictionary?) {
    idst.set(properties?.propertyValues)
}
public func CGImageDestinationFinalize(_ idst: CGImageDestination) -> Bool { idst.finalize() }
public func CGImageDestinationCopyTypeIdentifiers() -> CFArray { destinationTypes as NSArray }
public func CGImageDestinationGetTypeID() -> CFTypeID { UInt(bitPattern: ObjectIdentifier(CGImageDestination.self)) }

// MARK: - Property values

private func real(_ value: Any?) -> Double? {
    guard let number = value as? NSNumber, number.doubleValue.isFinite else { return nil }
    return number.doubleValue
}

/// A value of an integer type: a floating-point one does not count (U20).
private func integer(_ value: Any?) -> Int? {
    guard let number = value as? NSNumber, !["f", "d"].contains(String(cString: number.objCType)) else { return nil }
    return number.intValue
}

/// A loop count counts in either type, as long as it is whole (U28).
private func wholeNumber(_ value: Any?) -> Int? {
    integer(value) ?? real(value).flatMap { Int(exactly: $0) }
}

/// What the properties of one image put into its file.
struct ImageMetadata {
    var orientation: Int?
    var dpi: (x: Double, y: Double)?
    var resolution: (x: Double, y: Double)?
    var resolutionUnit: Int?
    var artist: String?
    var texts: [(key: String, text: String)] = []
    var comment: String?
    var copyright: String?

    init(_ properties: [AnyHashable: Any], separateResolution: Bool = false) {
        let tiff = dictionary(properties, kCGImagePropertyTIFFDictionary,
                              ["Orientation", "XResolution", "YResolution", "ResolutionUnit"])
        _ = dictionary(properties, kCGImagePropertyExifDictionary, ["ColorSpace", "PixelXDimension", "PixelYDimension"])
        let png = dictionary(properties, kCGImagePropertyPNGDictionary, [
            "Title", "Description", "Author", "Copyright", "Software", "Comment", "Disclaimer", "Warning",
            "Creation Time", "ModificationTime", "XPixelsPerMeter", "YPixelsPerMeter", "Gamma", "sRGBIntent",
            "Chromaticities", "InterlaceType", "kCGImagePropertyPNGCompressionFilter", "LoopCount",
            "DelayTime", "UnclampedDelayTime",
        ])
        _ = dictionary(properties, kCGImagePropertyJFIFDictionary,
                       ["XDensity", "YDensity", "DensityUnit", "IsProgressive", "JFIFVersion"])
        for name in ["{GPS}", "{IPTC}", "{ExifAux}"] where properties[name] is [AnyHashable: Any] {
            nashiUnimplemented("CGImageDestinationFinalize")
        }
        // U20.
        orientation = (integer(properties[kCGImagePropertyOrientation]) ?? integer(tiff[kCGImagePropertyTIFFOrientation]))
            .map { (1...8).contains($0) ? $0 : 1 }
        // U21: one of the two alone is dropped.
        if let x = real(properties[kCGImagePropertyDPIWidth]), let y = real(properties[kCGImagePropertyDPIHeight]),
           x > 0, y > 0 {
            dpi = (x, y)
        }
        let x = real(tiff[kCGImagePropertyTIFFXResolution]) ?? (separateResolution ? nil : dpi?.x)
        let y = real(tiff[kCGImagePropertyTIFFYResolution]) ?? (separateResolution ? nil : dpi?.y)
        if let x, let y, x > 0, y > 0 { resolution = (x, y) }
        resolutionUnit = integer(tiff[kCGImagePropertyTIFFResolutionUnit]).flatMap { (1...3).contains($0) ? $0 : nil }
            ?? (resolution == nil ? nil : 2)
        // U22: the comment goes to Exif, the times nowhere.
        for key in ["Title", "Description", "Author", "Copyright", "Software", "Disclaimer", "Warning"] {
            if let text = png[key] as? String { texts.append((key, text)) }
        }
        // An author is read back as TIFF Artist where a resolution or its unit is stated
        // (`jpeg_to_jpeg_nested_resolution_remove`).
        if resolution != nil || resolutionUnit != nil { artist = png[kCGImagePropertyPNGAuthor] as? String }
        comment = png[kCGImagePropertyPNGComment] as? String
        copyright = png[kCGImagePropertyPNGCopyright] as? String
    }
}

/// The nested dictionary under `name`, which may hold only keys that are written or recorded as ignored.
private func dictionary(_ properties: [AnyHashable: Any], _ name: String, _ known: Set<String>) -> [AnyHashable: Any] {
    guard let nested = properties[name] as? [AnyHashable: Any] else { return [:] }
    for (key, value) in nested where !(value is NSNull) {
        guard let key = key as? String, known.contains(key) else { nashiUnimplemented("CGImageDestinationFinalize") }
    }
    return nested
}

// MARK: - Pixels

/// Samples of 8 or 16 bits, the color components of each pixel followed by its alpha.
struct Raster {
    var width: Int
    var height: Int
    let colors: Int
    let hasAlpha: Bool
    var premultiplied: Bool
    let depth: Int
    var samples: [UInt16]
    /// The color components are of Display P3, not of sRGB.
    var displayP3 = false
    var maximum: Int { (1 << depth) - 1 }

    init(width: Int, height: Int, colors: Int, hasAlpha: Bool, premultiplied: Bool, depth: Int) {
        self.width = width
        self.height = height
        self.colors = colors
        self.hasAlpha = hasAlpha
        self.premultiplied = premultiplied
        self.depth = depth
        samples = [UInt16](repeating: 0, count: width * height * (colors + 1))
    }

    /// Nil when the provider does not hold the image's bytes.
    /// `deviceCMYK` takes that space's four components as they are, which only a JPEG can hold.
    init?(_ image: CGImage, unsupported: String = "CGImageDestinationFinalize", deviceCMYK: Bool = false) {
        let bits = image.bitsPerComponent, pixel = image.bitsPerPixel
        let alpha = Int(image.bitmapInfo.rawValue & 31)
        let order = image.bitmapInfo.rawValue & 28672
        guard !image.bitmapInfo.contains(.floatComponents), image.bitmapInfo.rawValue & 983040 == 0,
              [1, 2, 4, 8, 16].contains(bits) else { nashiUnimplemented(unsupported) }
        var colors = 1
        var table: [UInt8]? = nil
        var displayP3 = false
        if var space = image.colorSpace {
            if space.model == .indexed {
                guard image.decode == nil, bits <= 8, alpha == 0, let base = space.baseColorSpace else {
                    nashiUnimplemented(unsupported)
                }
                table = space.colorTable
                space = base
            }
            switch space.rasterSpaceName {
            case "kCGColorSpaceDeviceRGB", CGColorSpace.sRGB: colors = 3
            case CGColorSpace.displayP3:
                colors = 3
                displayP3 = true
            case "kCGColorSpaceDeviceGray", CGColorSpace.genericGrayGamma2_2: colors = 1
            case CGColorSpace.genericCMYK: colors = 4
            case "kCGColorSpaceDeviceCMYK" where deviceCMYK: colors = 4
            default: nashiUnimplemented(unsupported)
            }
        }
        let inPixel = table == nil ? colors : 1
        let alphaFirst = alpha == 2 || alpha == 4
        let skipped = alpha == 5 || alpha == 6
        let hasAlpha = image.isMask || (alpha >= 1 && alpha <= 4)
        let channels = inPixel + (alpha == 0 ? 0 : 1)
        guard pixel == channels * bits, !(image.isMask && alpha != 0) else { nashiUnimplemented(unsupported) }
        // Where each of the pixel's components lies, in bytes, or in samples of 16 bits.
        var position = Array(0..<channels)
        var littleWords = false
        switch (bits, order) {
        case (_, 0): break
        case (8, 12288), (8, 16384), (16, 12288), (16, 16384): break
        case (8, 8192) where pixel == 32, (8, 4096) where pixel == 16: position.reverse()
        case (16, 4096): littleWords = true
        default: nashiUnimplemented(unsupported)
        }
        guard let data = image.dataProvider?.nashiBytes else { return nil }
        let row = (image.width * pixel + 7) / 8
        let (before, overflow) = (image.height - 1).multipliedReportingOverflow(by: image.bytesPerRow)
        guard !overflow, data.count >= row, before <= data.count - row else { return nil }
        self.init(width: image.width, height: image.height, colors: colors, hasAlpha: hasAlpha,
                  premultiplied: alpha == 1 || alpha == 2, depth: bits == 16 ? 16 : 8)
        self.displayP3 = displayP3
        let sourceMaximum = (1 << bits) - 1
        let maximum = self.maximum
        let decode = image.decode.map { pointer in (0..<(colors * 2)).map { Double(pointer[$0]) } }
        let width = self.width, height = self.height, stride = image.bytesPerRow
        data.withUnsafeBytes { bytes in
            var values = [Int](repeating: 0, count: channels)
            for y in 0..<height {
                for x in 0..<width {
                    for channel in 0..<channels {
                        let value: Int
                        if bits == 8 {
                            value = Int(bytes[y * stride + x * channels + position[channel]])
                        } else if bits == 16 {
                            let offset = y * stride + (x * channels + channel) * 2
                            let a = Int(bytes[offset]), b = Int(bytes[offset + 1])
                            value = littleWords ? b << 8 | a : a << 8 | b
                        } else {
                            let bit = x * pixel + channel * bits
                            value = Int(bytes[y * stride + bit / 8]) >> (8 - bits - bit % 8) & sourceMaximum
                        }
                        values[channel] = value
                    }
                    let start = (y * width + x) * (colors + 1)
                    let firstColor = alphaFirst || (skipped && alpha == 6) ? 1 : 0
                    var coverage = maximum
                    if image.isMask {
                        var sample = Double(values[0]) / Double(sourceMaximum)
                        if let decode { sample = decode[0] + sample * (decode[1] - decode[0]) }
                        coverage = Self.scaled(sample, maximum)
                    } else {
                        if hasAlpha { coverage = values[alphaFirst ? 0 : inPixel] * maximum / sourceMaximum }
                        for color in 0..<colors {
                            var value: Int
                            if let table {
                                let entry = values[0] * colors + color
                                value = entry < table.count ? Int(table[entry]) : 0
                            } else {
                                value = values[firstColor + color] * maximum / sourceMaximum
                                if let decode {
                                    let sample = Double(value) / Double(maximum)
                                    value = Self.scaled(decode[2 * color] + sample * (decode[2 * color + 1] - decode[2 * color]), maximum)
                                }
                            }
                            samples[start + color] = UInt16(value)
                        }
                    }
                    samples[start + colors] = UInt16(coverage)
                }
            }
        }
    }

    static func scaled(_ value: Double, _ maximum: Int) -> Int {
        value >= 1 ? maximum : value > 0 ? Int((value * Double(maximum)).rounded()) : 0
    }

    mutating func unpremultiply() {
        guard hasAlpha && premultiplied else { return }
        let maximum = self.maximum
        for start in stride(from: 0, to: samples.count, by: colors + 1) {
            let alpha = Int(samples[start + colors])
            for color in 0..<colors {
                let value = Int(samples[start + color])
                samples[start + color] = UInt16(alpha == 0 ? 0 : min(maximum, (value * maximum + alpha / 2) / alpha))
            }
        }
        premultiplied = false
    }

    /// An opaque raster of the image over `background`.
    mutating func flatten(over background: [Int]) {
        let maximum = self.maximum
        for start in stride(from: 0, to: samples.count, by: colors + 1) {
            let alpha = Int(samples[start + colors])
            for color in 0..<colors {
                let value = Int(samples[start + color])
                let own = premultiplied ? value * maximum : value * alpha
                samples[start + color] = UInt16(min(maximum, (own + background[color] * (maximum - alpha) + maximum / 2) / maximum))
            }
            samples[start + colors] = UInt16(maximum)
        }
    }

    /// The samples in sRGB, clipped to its gamut.
    mutating func convertToSRGB() {
        guard displayP3 else { return }
        unpremultiply()
        let maximum = self.maximum
        var known: [UInt64: [UInt16]] = [:]
        for start in stride(from: 0, to: samples.count, by: colors + 1) {
            let key = UInt64(samples[start]) << 32 | UInt64(samples[start + 1]) << 16 | UInt64(samples[start + 2])
            let converted = known[key] ?? CGColor.nashiConvertRGB(
                (0..<3).map { Double(samples[start + $0]) / Double(maximum) }, fromP3: true, toP3: false)
                .map { UInt16(Self.scaled($0, maximum)) }
            known[key] = converted
            for color in 0..<3 { samples[start + color] = converted[color] }
        }
        displayP3 = false
    }

    /// The sample nearest to the start of each pixel of the new size: one pixel takes the first (`png_max_1`).
    func resized(width newWidth: Int, height newHeight: Int) -> Raster {
        var result = Raster(width: newWidth, height: newHeight, colors: colors, hasAlpha: hasAlpha,
                            premultiplied: hasAlpha, depth: depth)
        result.displayP3 = displayP3
        result.premultiplied = premultiplied
        let channels = colors + 1
        for y in 0..<newHeight {
            for x in 0..<newWidth {
                let from = (y * height / newHeight * width + x * width / newWidth) * channels
                let to = (y * newWidth + x) * channels
                for index in 0..<channels { result.samples[to + index] = samples[from + index] }
            }
        }
        return result
    }

    /// Scaled so that the longer side is `limit` (U31); the other side rounds down.
    func fitting(_ limit: Int) -> Raster {
        let long = max(width, height)
        if limit == long { return self }
        return resized(width: max(1, width * limit / long), height: max(1, height * limit / long))
    }

    /// Packed rows, without alpha when `alpha` is false; 16-bit samples are big-endian.
    func packed(alpha: Bool) -> [UInt8] {
        let channels = colors + (alpha ? 1 : 0)
        var bytes: [UInt8] = []
        bytes.reserveCapacity(width * height * channels * depth / 8)
        for start in stride(from: 0, to: samples.count, by: colors + 1) {
            for sample in samples[start..<(start + channels)] {
                if depth == 16 { bytes.append(UInt8(sample >> 8)) }
                bytes.append(UInt8(truncatingIfNeeded: sample))
            }
        }
        return bytes
    }
}

/// The image's samples at the size its options ask for, or nil when they cannot be had.
private func raster(_ image: CGImage, _ options: [AnyHashable: Any], deviceCMYK: Bool = false) -> Raster? {
    // JPEG's largest side; a larger image is not written in either format.
    let largest = 65500
    var limit: Int? = nil
    if let number = real(options[kCGImageDestinationImageMaxPixelSize]), number >= 1 {
        guard number <= Double(largest) else { return nil }
        limit = Int(number)
    }
    guard image.width <= largest, image.height <= largest,
          var raster = Raster(image, deviceCMYK: deviceCMYK) else { return nil }
    if options[kCGImageDestinationOptimizeColorForSharing] as? Bool == true { raster.convertToSRGB() }
    return limit.map { raster.fitting($0) } ?? raster
}

// MARK: - PNG

/// `plainSRGB` writes the sRGB chunk without gAMA and cHRM; `oneBit` packs gray samples of 0 and the maximum.
func encodePNG(_ raster: Raster, _ properties: [AnyHashable: Any], animationFrame: Bool,
               plainSRGB: Bool = false, oneBit: Bool = false) -> [UInt8]? {
    var pixels = raster
    let metadata = ImageMetadata(properties)
    let png = properties[kCGImagePropertyPNGDictionary] as? [AnyHashable: Any] ?? [:]
    if pixels.colors == 4 { nashiUnimplemented("CGImageDestinationFinalize") }
    pixels.unpremultiply()
    var bytes = pixels.packed(alpha: pixels.hasAlpha)
    var gray = pixels.colors == 1
    var alpha = pixels.hasAlpha
    if oneBit { bytes = bytes.map { $0 == 0 ? 0 : 1 } }
    // The frames of an animation share one header: all are RGB with alpha (U13).
    if animationFrame {
        if pixels.depth != 8 { nashiUnimplemented("CGImageDestinationFinalize") }
        bytes = []
        for start in stride(from: 0, to: pixels.samples.count, by: pixels.colors + 1) {
            for color in 0..<3 { bytes.append(UInt8(pixels.samples[start + (gray ? 0 : color)])) }
            bytes.append(UInt8(pixels.samples[start + pixels.colors]))
        }
        gray = false
        alpha = true
    }
    var options = NashiPNGOptions()
    options.display_p3 = pixels.displayP3 ? 1 : 0
    options.gray = gray ? 1 : 0
    options.alpha = alpha ? 1 : 0
    options.depth = oneBit ? 1 : Int32(pixels.depth)
    options.filters = (integer(png[kCGImagePropertyPNGCompressionFilter]) ?? 0) > 0
        ? Int32(integer(png[kCGImagePropertyPNGCompressionFilter])! & 0xf8) : 0
    options.interlace = integer(png[kCGImagePropertyPNGInterlaceType]) == 1 && !animationFrame ? 1 : 0
    let gamma = real(png[kCGImagePropertyPNGGamma]).flatMap { $0 > 0 && $0 <= 1000 ? $0 : nil }
    let chromaticity = (png[kCGImagePropertyPNGChromaticities] as? [Any]).flatMap { values -> [Double]? in
        let numbers = values.compactMap { real($0) }
        return values.count == 8 && numbers.count == 8 && numbers.allSatisfy { $0 >= 0 && $0 <= 1 } ? numbers : nil
    }
    // U22: given calibration replaces the sRGB chunk. A gray file carries neither.
    let intent = integer(png[kCGImagePropertyPNGsRGBIntent]).flatMap { (0...3).contains($0) ? $0 : nil } ?? 0
    options.srgb_intent = gray || pixels.displayP3 || gamma != nil || chromaticity != nil ? -1 : Int32(intent)
    options.gamma = gamma ?? 0
    options.plain_srgb = plainSRGB ? 1 : 0
    if let dpi = metadata.dpi {
        func perMeter(_ value: Double) -> UInt32 { UInt32(min(max((value / 0.0254).rounded(), 1), Double(Int32.max))) }
        options.pixels_per_meter_x = perMeter(dpi.x)
        options.pixels_per_meter_y = perMeter(dpi.y)
    }
    // Exif names the color space of sRGB alone.
    let exif = exifData(metadata, ExifImage(width: pixels.width, height: pixels.height,
                                            srgb: !gray && !pixels.displayP3), thumbnail: nil, iptc: true)

    var strings: [UnsafeMutablePointer<CChar>] = []
    defer { strings.forEach { free($0) } }
    func kept(_ string: String) -> UnsafePointer<CChar> {
        strings.append(strdup(string)!)
        return UnsafePointer(strings.last!)
    }
    let texts = metadata.texts.map { entry in
        NashiPNGText(keyword: kept(entry.key), text: kept(entry.text),
                     utf8: entry.text.unicodeScalars.allSatisfy { $0.isASCII } ? 0 : 1)
    }
    var encoded = NashiEncoded()
    defer { nashi_encoded_free(&encoded) }
    let success = (chromaticity ?? []).withUnsafeBufferPointer { chromaticityBuffer in
        texts.withUnsafeBufferPointer { textBuffer in
            exif.withUnsafeBufferPointer { exifBuffer in
                options.chromaticity = chromaticity == nil ? nil : chromaticityBuffer.baseAddress
                options.texts = textBuffer.baseAddress
                options.text_count = Int32(textBuffer.count)
                options.exif = exifBuffer.baseAddress
                options.exif_size = exifBuffer.count
                return bytes.withUnsafeBufferPointer {
                    nashi_destination_png($0.baseAddress, UInt32(pixels.width), UInt32(pixels.height), &options, &encoded)
                }
            }
        }
    }
    guard success != 0 else { return nil }
    return Array(UnsafeBufferPointer(start: encoded.bytes, count: encoded.size))
}

private func bigEndian(_ value: Int, _ count: Int = 4) -> [UInt8] {
    (0..<count).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
}

private func chunk(_ kind: String, _ body: [UInt8]) -> [UInt8] {
    let payload = Array(kind.utf8) + body
    let crc = payload.withUnsafeBufferPointer { nashi_png_chunk_crc($0.baseAddress, $0.count) }
    return bigEndian(body.count) + payload + bigEndian(Int(crc))
}

private func chunks(_ png: [UInt8]) -> [(kind: String, body: [UInt8])] {
    var result: [(String, [UInt8])] = []
    var offset = 8
    while offset + 12 <= png.count {
        let length = (0..<4).reduce(0) { $0 << 8 | Int(png[offset + $1]) }
        result.append((String(decoding: png[(offset + 4)..<(offset + 8)], as: UTF8.self),
                       Array(png[(offset + 8)..<(offset + 8 + length)])))
        offset += length + 12
    }
    return result
}

/// An APNG of whole frames of one size, the first of them the default image.
private func animation(_ frames: [(png: [UInt8], delay: Double)], loopCount: Int) -> [UInt8] {
    var result = Array(frames[0].png.prefix(8))
    var sequence = 0
    for (number, frame) in frames.enumerated() {
        let parts = chunks(frame.png)
        let header = parts[0].body
        if number == 0 {
            for part in parts where part.kind != "IDAT" && part.kind != "IEND" { result += chunk(part.kind, part.body) }
            result += chunk("acTL", bigEndian(frames.count) + bigEndian(loopCount))
        }
        // Milliseconds, or whole seconds past what 16 bits of them hold.
        let fine = frame.delay <= 65.535
        var control = bigEndian(sequence) + Array(header[0..<8]) + bigEndian(0) + bigEndian(0)
        control += bigEndian(Int(min((frame.delay * (fine ? 1000 : 1)).rounded(), 65535)), 2)
        control += bigEndian(fine ? 1000 : 1, 2) + [0, 0]
        result += chunk("fcTL", control)
        sequence += 1
        for part in parts where part.kind == "IDAT" {
            if number == 0 {
                result += chunk("IDAT", part.body)
            } else {
                result += chunk("fdAT", bigEndian(sequence) + part.body)
                sequence += 1
            }
        }
    }
    return result + chunk("IEND", [])
}

// MARK: - JPEG

private func encodeJPEG(_ image: CGImage, _ metadata: ImageMetadata, _ properties: [AnyHashable: Any]) -> [UInt8]? {
    guard var pixels = raster(image, properties, deviceCMYK: true) else { return nil }
    if pixels.hasAlpha {
        if pixels.colors == 4 { nashiUnimplemented("CGImageDestinationFinalize") }
        pixels.flatten(over: background(properties, colors: pixels.colors, maximum: pixels.maximum))
    }
    var thumbnail: [UInt8]? = nil
    if (properties[kCGImageDestinationEmbedThumbnail] as? Bool) == true {
        // The longer side is 160, also for a smaller image, and the thumbnail's quality is its own
        // (Tests/JPEGTablesApp/recorded-launch.json).
        let small = pixels.fitting(160)
        guard let data = jpegStream(small, quality: 0.5, progressive: false, density: (72, 72),
                                    exif: nil, iptc: nil) else { return nil }
        thumbnail = data
    }
    let written = ExifImage(width: pixels.width, height: pixels.height,
                            srgb: pixels.colors == 3 && !pixels.displayP3)
    guard let segments = jpegSegments(metadata, properties, written, thumbnail: thumbnail) else { return nil }
    var quality = defaultQuality
    if let number = properties[kCGImageDestinationLossyCompressionQuality] as? NSNumber, !number.doubleValue.isNaN {
        // U29.
        quality = min(max(number.doubleValue, 0), 1)
    }
    return jpegStream(pixels, quality: quality, progressive: segments.progressive, density: segments.density,
                      exif: segments.exif, iptc: segments.iptc)
}

/// What a JPEG file says beside its pixels, or nil when a block is larger than a marker segment holds.
func jpegSegments(_ metadata: ImageMetadata, _ properties: [AnyHashable: Any], _ image: ExifImage,
                          thumbnail: [UInt8]?)
    -> (progressive: Bool, density: (Int, Int), exif: [UInt8]?, iptc: [UInt8]?)? {
    let app1: [UInt8]? = Array("Exif\0\0".utf8) + exifData(metadata, image, thumbnail: thumbnail, iptc: false)
    let app13 = iptcData(metadata)
    guard (app1?.count ?? 0) <= 65533, (app13?.count ?? 0) <= 65533 else { return nil }
    let jfif = properties[kCGImagePropertyJFIFDictionary] as? [AnyHashable: Any]
    func density(_ value: Double?) -> Int { value.map { Int(min(max($0.rounded(), 1), 65535)) } ?? 72 }
    // U23: the supplied densities are not used.
    return ((jfif?[kCGImagePropertyJFIFIsProgressive] as? Bool) == true,
            (density(metadata.dpi?.x), density(metadata.dpi?.y)), app1, app13)
}

/// The source's coefficients under the destination's metadata: the decoded pixels stay (U17).
private func transcodeJPEG(_ source: Data, _ metadata: ImageMetadata, _ properties: [AnyHashable: Any],
                           _ image: ExifImage) -> [UInt8]? {
    guard let segments = jpegSegments(metadata, properties, image, thumbnail: nil) else { return nil }
    let bytes = [UInt8](source)
    return withJPEGOptions(progressive: segments.progressive, density: segments.density, exif: segments.exif,
                           iptc: segments.iptc) { options, encoded in
        bytes.withUnsafeBufferPointer { nashi_transcode_jpeg($0.baseAddress, $0.count, options, encoded) }
    }
}

/// Runs a C encoder with `exif` and `iptc` held, and takes its output.
private func withJPEGOptions(quality: Double = 0, progressive: Bool, density: (Int, Int), exif: [UInt8]?, iptc: [UInt8]?,
                             _ encode: (UnsafeMutablePointer<NashiJPEGOptions>, UnsafeMutablePointer<NashiEncoded>) -> Int32)
    -> [UInt8]? {
    var options = NashiJPEGOptions()
    options.quality = quality
    options.progressive = progressive ? 1 : 0
    options.density_x = UInt32(density.0)
    options.density_y = UInt32(density.1)
    var encoded = NashiEncoded()
    defer { nashi_encoded_free(&encoded) }
    let success = (exif ?? []).withUnsafeBufferPointer { exifBuffer in
        (iptc ?? []).withUnsafeBufferPointer { iptcBuffer in
            options.exif = exifBuffer.baseAddress
            options.exif_size = exifBuffer.count
            options.iptc = iptcBuffer.baseAddress
            options.iptc_size = iptcBuffer.count
            return encode(&options, &encoded)
        }
    }
    guard success != 0 else { return nil }
    return Array(UnsafeBufferPointer(start: encoded.bytes, count: encoded.size))
}

// The tables of a file written without a quality (Tests/JPEGTablesApp/recorded-launch.json).
private let defaultQuality = 0.75

private func background(_ properties: [AnyHashable: Any], colors: Int, maximum: Int) -> [Int] {
    // A color with an alpha below one is not a background (`jpeg_alpha_alpha`).
    guard let color = properties[kCGImageDestinationBackgroundColor] as? CGColor, color.alpha == 1 else {
        return Array(repeating: maximum, count: colors)
    }
    let space = CGColorSpace(name: colors == 1 ? CGColorSpace.genericGrayGamma2_2 : CGColorSpace.sRGB)!
    guard let components = color.converted(to: space, intent: .defaultIntent, options: nil)?.components else {
        nashiUnimplemented("CGImageDestinationFinalize")
    }
    return components.prefix(colors).map { Raster.scaled(Double($0), maximum) }
}

func jpegStream(_ pixels: Raster, quality: Double, progressive: Bool, density: (Int, Int),
                exif: [UInt8]?, iptc: [UInt8]?) -> [UInt8]? {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(pixels.width * pixels.height * pixels.colors)
    for start in stride(from: 0, to: pixels.samples.count, by: pixels.colors + 1) {
        for color in 0..<pixels.colors {
            var value = Int(pixels.samples[start + color])
            if pixels.depth == 16 { value = (value * 255 + 32767) / 65535 }
            bytes.append(UInt8(pixels.colors == 4 ? 255 - value : value))
        }
    }
    return withJPEGOptions(quality: quality, progressive: progressive, density: density, exif: exif,
                           iptc: iptc) { options, encoded in
        return (pixels.displayP3 ? displayP3Profile : []).withUnsafeBufferPointer { profile in
            options.pointee.icc = profile.baseAddress
            options.pointee.icc_size = profile.count
            return bytes.withUnsafeBufferPointer {
                nashi_destination_jpeg($0.baseAddress, UInt32(pixels.width), UInt32(pixels.height),
                                       Int32(pixels.colors), options, encoded)
            }
        }
    }
}

// MARK: - Metadata blocks

private struct ExifEntry {
    let tag: Int
    let type: Int
    let count: Int
    let value: [UInt8]
    static func short(_ tag: Int, _ value: Int) -> ExifEntry {
        ExifEntry(tag: tag, type: 3, count: 1, value: bigEndian(value, 2))
    }
    static func long(_ tag: Int, _ value: Int) -> ExifEntry {
        ExifEntry(tag: tag, type: 4, count: 1, value: bigEndian(value))
    }
    static func rational(_ tag: Int, _ value: Double) -> ExifEntry {
        let denominator = value == value.rounded() ? 1.0 : 10000.0
        let numerator = min(max((value * denominator).rounded(), 0), Double(UInt32.max))
        return ExifEntry(tag: tag, type: 5, count: 1, value: bigEndian(Int(numerator)) + bigEndian(Int(denominator)))
    }
}

private func directorySize(_ entries: [ExifEntry]) -> Int {
    2 + 12 * entries.count + 4 + entries.reduce(0) { $0 + ($1.value.count > 4 ? ($1.value.count + 1) & ~1 : 0) }
}

/// A TIFF directory that starts at `offset`; the entries are in the order of their tags.
private func directory(_ entries: [ExifEntry], at offset: Int, next: Int) -> [UInt8] {
    var head = bigEndian(entries.count, 2)
    var tail: [UInt8] = []
    let values = offset + 2 + 12 * entries.count + 4
    for entry in entries {
        head += bigEndian(entry.tag, 2) + bigEndian(entry.type, 2) + bigEndian(entry.count)
        if entry.value.count > 4 {
            head += bigEndian(values + tail.count)
            tail += entry.value
            if tail.count % 2 != 0 { tail.append(0) }
        } else {
            head += entry.value + Array(repeating: 0, count: 4 - entry.value.count)
        }
    }
    return head + bigEndian(next) + tail
}

/// What Exif says of the image itself.
struct ExifImage {
    let width: Int
    let height: Int
    let srgb: Bool
}

private func isSRGB(_ space: CGColorSpace?) -> Bool {
    space?.rasterSpaceName == CGColorSpace.sRGB || space == CGColorSpaceCreateDeviceRGB()
}

/// The TIFF block of Exif. `iptc` puts the IPTC records that PNG text has no other place for into it.
private func exifData(_ metadata: ImageMetadata, _ image: ExifImage, thumbnail: [UInt8]?, iptc: Bool) -> [UInt8] {
    var primary: [ExifEntry] = []
    var detail: [ExifEntry] = []
    if let orientation = metadata.orientation { primary.append(.short(0x112, orientation)) }
    if let resolution = metadata.resolution {
        primary += [.rational(0x11a, resolution.x), .rational(0x11b, resolution.y)]
    }
    if let unit = metadata.resolutionUnit { primary.append(.short(0x128, unit)) }
    if let artist = metadata.artist {
        let text = Array(artist.utf8) + [0]
        primary.append(ExifEntry(tag: 0x13b, type: 2, count: text.count, value: text))
    }
    if let copyright = metadata.copyright {
        let text = Array(copyright.utf8) + [0]
        primary.append(ExifEntry(tag: 0x8298, type: 2, count: text.count, value: text))
    }
    if iptc, let records = iimRecords(metadata, keys: [("Author", 80), ("Copyright", 116)]) {
        primary.append(ExifEntry(tag: 0x83bb, type: 7, count: records.count, value: records))
    }
    if let comment = metadata.comment {
        let ascii = comment.unicodeScalars.allSatisfy { $0.isASCII }
        let text = ascii ? Array("ASCII\0\0\0".utf8) + Array(comment.utf8)
            : Array("UNICODE\0".utf8) + comment.utf16.flatMap { bigEndian(Int($0), 2) }
        detail.append(ExifEntry(tag: 0x9286, type: 7, count: text.count, value: text))
    }
    if image.srgb { detail.append(.short(0xa001, 1)) }
    detail += [.long(0xa002, image.width), .long(0xa003, image.height)]
    primary.append(.long(0x8769, 0))
    let privateOffset = 8 + directorySize(primary)
    primary[primary.count - 1] = .long(0x8769, privateOffset)
    let thumbnailOffset = privateOffset + directorySize(detail)
    var result = Array("MM\0*".utf8) + bigEndian(8)
    result += directory(primary, at: 8, next: thumbnail == nil ? 0 : thumbnailOffset)
    result += directory(detail, at: privateOffset, next: 0)
    if let thumbnail {
        var entries: [ExifEntry] = [.short(0x103, 6), .long(0x201, 0), .long(0x202, thumbnail.count)]
        entries[1] = .long(0x201, thumbnailOffset + directorySize(entries))
        result += directory(entries, at: thumbnailOffset, next: 0) + thumbnail
    }
    return result
}

/// The IPTC records (IIM) of the named PNG texts, or nil for none. Record 1:90 names UTF-8.
private func iimRecords(_ metadata: ImageMetadata, keys: [(String, UInt8)]) -> [UInt8]? {
    var records: [UInt8] = []
    for (key, dataset) in keys {
        for entry in metadata.texts where entry.key == key {
            let text = Array(entry.text.utf8.prefix(32767))
            records += [0x1c, 2, dataset] + bigEndian(text.count, 2) + text
        }
    }
    return records.isEmpty ? nil : [0x1c, 1, 90, 0, 3, 0x1b, 0x25, 0x47] + records
}

/// The APP13 block a JPEG file keeps the text of the PNG properties in (U22), or nil for none.
private func iptcData(_ metadata: ImageMetadata) -> [UInt8]? {
    guard let records = iimRecords(metadata, keys: [("Title", 5), ("Author", 80), ("Copyright", 116),
                                                     ("Description", 120)]) else { return nil }
    var result = Array("Photoshop 3.0\0".utf8) + Array("8BIM".utf8) + [4, 4, 0, 0]
    result += bigEndian(records.count) + records
    if records.count % 2 != 0 { result.append(0) }
    return result
}

// MARK: - Color profile

/// An ICC version 4 matrix profile of Display P3: the P3 D65 primaries and white point brought to D50
/// by the Bradford transform, with the sRGB transfer function.
private let displayP3Profile: [UInt8] = {
    func fixed(_ value: Double) -> [UInt8] { bigEndian(Int((value * 65536).rounded()) & 0xffff_ffff) }
    func xyz(_ x: Double, _ y: Double, _ z: Double) -> [UInt8] {
        Array("XYZ \0\0\0\0".utf8) + fixed(x) + fixed(y) + fixed(z)
    }
    func text(_ value: String) -> [UInt8] {
        Array("mluc\0\0\0\0".utf8) + bigEndian(1) + bigEndian(12) + Array("enUS".utf8)
            + bigEndian(value.utf16.count * 2) + bigEndian(28) + value.utf16.flatMap { bigEndian(Int($0), 2) }
    }
    let curve = Array("para\0\0\0\0".utf8) + [0, 3, 0, 0]
        + [2.4, 1 / 1.055, 0.055 / 1.055, 1 / 12.92, 0.04045].flatMap(fixed)
    let tags: [(String, [UInt8])] = [
        ("desc", text("Display P3")), ("cprt", text("Public domain")), ("wtpt", xyz(0.9642, 1, 0.8249)),
        ("rXYZ", xyz(0.515121, 0.241196, -0.001053)), ("gXYZ", xyz(0.291977, 0.692245, 0.041885)),
        ("bXYZ", xyz(0.157104, 0.066574, 0.784073)), ("rTRC", curve), ("gTRC", curve), ("bTRC", curve),
    ]
    var table = bigEndian(tags.count)
    var data: [UInt8] = []
    let start = 128 + 4 + 12 * tags.count
    for (name, body) in tags {
        table += Array(name.utf8) + bigEndian(start + data.count) + bigEndian(body.count)
        data += body + Array(repeating: 0, count: (4 - body.count % 4) % 4)
    }
    var header = bigEndian(start + data.count) + bigEndian(0) + bigEndian(0x0400_0000)
    header += Array("mntrRGB XYZ ".utf8) + [7, 234, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0] + Array("acsp".utf8)
    header += Array(repeating: 0, count: 68 - header.count) + fixed(0.9642) + fixed(1) + fixed(0.8249)
    header += Array(repeating: 0, count: 128 - header.count)
    return header + table + data
}()

// docs/spec/CoreGraphics/LayersAndConsumers.md.
public func CGImageDestinationCreateWithDataConsumer(_ consumer: CGDataConsumer, _ type: CFString, _ count: Int,
                                                     _ options: CFDictionary?) -> CGImageDestination? {
    CGImageDestination(.consumer(consumer), type: type, count: count,
                       member: "CGImageDestinationCreateWithDataConsumer")
}
