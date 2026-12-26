// SPDX-License-Identifier: Apache-2.0
public import CoreGraphics
@_exported import class CoreGraphics.CFMutableData
@_exported import typealias CoreGraphics.CFTypeID
@_exported import typealias Foundation.CFArray
internal import CNashiImageCodecs
internal import NashiRuntime
internal import FoundationEssentials

extension CGImageSourceStatus: RawRepresentable {
    public init?(rawValue: Int32) {
        self = unsafeBitCast(rawValue, to: CGImageSourceStatus.self)
    }
}
extension CGImagePropertyOrientation: RawRepresentable {
    public init?(rawValue: UInt32) {
        self = unsafeBitCast(rawValue, to: CGImagePropertyOrientation.self)
    }
}

// Constant values from memo U3.
public let kCGImageSourceTypeIdentifierHint: CFString = "kCGImageSourceTypeIdentifierHint"
public let kCGImageSourceShouldAllowFloat: CFString = "kCGImageSourceShouldAllowFloat"
public let kCGImageSourceShouldCache: CFString = "kCGImageSourceShouldCache"
public let kCGImageSourceShouldCacheImmediately: CFString = "kCGImageSourceShouldCacheImmediately"
public let kCGImageSourceCreateThumbnailFromImageIfAbsent: CFString = "kCGImageSourceCreateThumbnailFromImageIfAbsent"
public let kCGImageSourceCreateThumbnailFromImageAlways: CFString = "kCGImageSourceCreateThumbnailFromImageAlways"
public let kCGImageSourceThumbnailMaxPixelSize: CFString = "kCGImageSourceThumbnailMaxPixelSize"
public let kCGImageSourceCreateThumbnailWithTransform: CFString = "kCGImageSourceCreateThumbnailWithTransform"
public let kCGImageSourceSubsampleFactor: CFString = "kCGImageSourceSubsampleFactor"
public let kCGImagePropertyFileContentsDictionary: CFString = "{FileContents}"
public let kCGImagePropertyFileSize: CFString = "FileSize"
public let kCGImagePropertyImageCount: CFString = "ImageCount"
public let kCGImagePropertyIsIndexed: CFString = "IsIndexed"
public let kCGImagePropertyImages: CFString = "Images"
public let kCGImagePropertyThumbnailImages: CFString = "ThumbnailImages"
public let kCGImagePropertyPrimaryImage: CFString = "PrimaryImage"
public let kCGImagePropertyIsFloat: CFString = "IsFloat"
public let kCGImagePropertyOrientation: CFString = "Orientation"
public let kCGImagePropertyPixelFormat: CFString = "PixelFormat"
public let kCGImagePropertyPixelWidth: CFString = "PixelWidth"
public let kCGImagePropertyPixelHeight: CFString = "PixelHeight"
public let kCGImagePropertyDPIHeight: CFString = "DPIHeight"
public let kCGImagePropertyDPIWidth: CFString = "DPIWidth"
public let kCGImagePropertyDepth: CFString = "Depth"
public let kCGImagePropertyHasAlpha: CFString = "HasAlpha"
public let kCGImagePropertyNamedColorSpace: CFString = "NamedColorSpace"
public let kCGImagePropertyProfileName: CFString = "ProfileName"
public let kCGImagePropertyColorModel: CFString = "ColorModel"
public let kCGImagePropertyColorModelRGB: CFString = "RGB"
public let kCGImagePropertyColorModelCMYK: CFString = "CMYK"
public let kCGImagePropertyColorModelGray: CFString = "Gray"
public let kCGImagePropertyColorModelLab: CFString = "Lab"
public let kCGImagePropertyHeight: CFString = "Height"
public let kCGImagePropertyWidth: CFString = "Width"
public let kCGImagePropertyBytesPerRow: CFString = "BytesPerRow"
public let kCGImagePropertyGIFDictionary: CFString = "{GIF}"
public let kCGImagePropertyGIFCanvasPixelHeight: CFString = "CanvasPixelHeight"
public let kCGImagePropertyGIFCanvasPixelWidth: CFString = "CanvasPixelWidth"
public let kCGImagePropertyGIFHasGlobalColorMap: CFString = "HasGlobalColorMap"
public let kCGImagePropertyGIFImageColorMap: CFString = "ImageColorMap"
public let kCGImagePropertyGIFFrameInfoArray: CFString = "FrameInfo"
public let kCGImagePropertyGIFDelayTime: CFString = "DelayTime"
public let kCGImagePropertyGIFUnclampedDelayTime: CFString = "UnclampedDelayTime"
public let kCGImagePropertyGIFLoopCount: CFString = "LoopCount"
public let kCGImagePropertyJFIFDictionary: CFString = "{JFIF}"
public let kCGImagePropertyJFIFXDensity: CFString = "XDensity"
public let kCGImagePropertyJFIFYDensity: CFString = "YDensity"
public let kCGImagePropertyJFIFDensityUnit: CFString = "DensityUnit"
public let kCGImagePropertyJFIFIsProgressive: CFString = "IsProgressive"
public let kCGImagePropertyJFIFVersion: CFString = "JFIFVersion"
public let kCGImagePropertyWebPDictionary: CFString = "{WebP}"
public let kCGImagePropertyWebPCanvasPixelHeight: CFString = "CanvasPixelHeight"
public let kCGImagePropertyWebPCanvasPixelWidth: CFString = "CanvasPixelWidth"
public let kCGImagePropertyWebPFrameInfoArray: CFString = "FrameInfo"
public let kCGImagePropertyWebPDelayTime: CFString = "DelayTime"
public let kCGImagePropertyWebPUnclampedDelayTime: CFString = "UnclampedDelayTime"
public let kCGImagePropertyWebPLoopCount: CFString = "LoopCount"
public let kCGImagePropertyPNGDictionary: CFString = "{PNG}"
public let kCGImagePropertyAPNGCanvasPixelHeight: CFString = "CanvasPixelHeight"
public let kCGImagePropertyAPNGCanvasPixelWidth: CFString = "CanvasPixelWidth"
public let kCGImagePropertyPNGXPixelsPerMeter: CFString = "XPixelsPerMeter"
public let kCGImagePropertyPNGYPixelsPerMeter: CFString = "YPixelsPerMeter"
public let kCGImagePropertyPNGGamma: CFString = "Gamma"
public let kCGImagePropertyPNGInterlaceType: CFString = "InterlaceType"
public let kCGImagePropertyPNGsRGBIntent: CFString = "sRGBIntent"
public let kCGImagePropertyPNGChromaticities: CFString = "Chromaticities"
public let kCGImagePropertyAPNGFrameInfoArray: CFString = "FrameInfo"
public let kCGImagePropertyAPNGDelayTime: CFString = "DelayTime"
public let kCGImagePropertyAPNGUnclampedDelayTime: CFString = "UnclampedDelayTime"
public let kCGImagePropertyAPNGLoopCount: CFString = "LoopCount"
public let kCGImagePropertyPNGTitle: CFString = "Title"
public let kCGImagePropertyPNGDescription: CFString = "Description"
public let kCGImagePropertyPNGComment: CFString = "Comment"
public let kCGImagePropertyPNGDisclaimer: CFString = "Disclaimer"
public let kCGImagePropertyPNGWarning: CFString = "Warning"
public let kCGImagePropertyPNGAuthor: CFString = "Author"
public let kCGImagePropertyPNGCopyright: CFString = "Copyright"
public let kCGImagePropertyPNGCreationTime: CFString = "Creation Time"
public let kCGImagePropertyPNGModificationTime: CFString = "ModificationTime"
public let kCGImagePropertyPNGSoftware: CFString = "Software"
public let kCGImagePropertyImageIndex: CFString = "ImageIndex"
public let kCGImagePropertyPNGPixelsAspectRatio: CFString = "PixelAspectRatio"
public let kCGImagePropertyPNGTransparency: CFString = "kCGImagePropertyPNGTransparency"
public let kCGImagePropertyTIFFDictionary: CFString = "{TIFF}"
public let kCGImagePropertyTIFFOrientation: CFString = "Orientation"
public let kCGImagePropertyTIFFXResolution: CFString = "XResolution"
public let kCGImagePropertyTIFFYResolution: CFString = "YResolution"
public let kCGImagePropertyTIFFResolutionUnit: CFString = "ResolutionUnit"
public let kCGImagePropertyExifDictionary: CFString = "{Exif}"
public let kCGImagePropertyExifColorSpace: CFString = "ColorSpace"
public let kCGImagePropertyExifPixelXDimension: CFString = "PixelXDimension"
public let kCGImagePropertyExifPixelYDimension: CFString = "PixelYDimension"

// Source identity and type recognition follow memo U6–U12, incremental state U57.
public final class CGImageSource: Hashable {
    fileprivate let received: ImageSourceData
    /// The source's data object while it can change (U12); its bytes are read again at each use.
    private var mutableObject: CFData?
    var data: Data {
        if let now = mutableObject?.nashiData, now != received.bytes { reset(now) }
        return received.bytes
    }
    fileprivate let incremental: Bool
    fileprivate var final: Bool
    fileprivate var updated = false
    // The type first recognized, which later recognized data keeps.
    private var establishedType: String?
    // The indices an incremental source has handed an image out for.
    fileprivate var handedOut: Set<Int> = []
    fileprivate var cached: [Int: [Int: CGImage]] = [:]
    private var heicInventory: HEICImage?
    fileprivate var heic: HEICImage? {
        guard type == "public.heic" else { return nil }
        if heicInventory == nil { heicInventory = HEICImage(data) }
        return heicInventory
    }
    private var animationStorage: ImageSourceAnimation?
    // The GIF or WebP reader of the current data.
    fileprivate var animation: ImageSourceAnimation? {
        let type = type // drops the reader of bytes that have changed
        if animationStorage == nil {
            switch type {
            case "com.compuserve.gif": animationStorage = GIFAnimation(data)
            case "org.webmproject.webp": animationStorage = WebPAnimation(data)
            default: break
            }
        }
        return animationStorage
    }
    private func reset(_ data: Data) {
        received.bytes = data
        establishedType = recognizedType == nil ? nil : establishedType ?? recognizedType
        cached.removeAll()
        animationStorage = nil
        heicInventory = nil
    }
    fileprivate func replace(_ object: CFData, final: Bool) {
        mutableObject = object.nashiIsMutable ? object : nil
        updated = true
        self.final = final
        reset(object.nashiData)
    }
    fileprivate init(incremental: Bool) {
        received = ImageSourceData(Data())
        self.incremental = incremental
        self.final = !incremental
    }
    public static func == (lhs: CGImageSource, rhs: CGImageSource) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
    fileprivate var type: String? {
        let recognized = recognizedType // notices changed bytes, which may establish the type
        return incremental ? establishedType : recognized
    }
    private var recognizedType: String? {
        if recognizesHEIC(data) { return "public.heic" }
        // U7, U10 and U39: recognition requires more than a format signature.
        if data.count >= 10 && data.starts(with: [137,80,78,71,13,10,26,10]) { return "public.png" }
        if data.count >= 5 && data.starts(with: [255,216,255]) {
            return data.count >= 24 ? "public.jpeg" : "public.mpo-image"
        }
        if data.count >= 18 && (data.starts(with: "GIF87a".utf8) || data.starts(with: "GIF89a".utf8)) { return "com.compuserve.gif" }
        if data.count >= 18 && data.starts(with: "RIFF".utf8) && data.dropFirst(8).starts(with: "WEBP".utf8) { return "org.webmproject.webp" }
        return nil
    }
}

public func CGImageSourceCreateWithData(_ data: CFData, _ options: CFDictionary?) -> CGImageSource? {
    let source = CGImageSource(incremental: false)
    source.replace(data, final: true)
    return source
}
public func CGImageSourceCreateIncremental(_ options: CFDictionary?) -> CGImageSource {
    CGImageSource(incremental: true)
}
public func CGImageSourceUpdateData(_ source: CGImageSource, _ data: CFData, _ final: Bool) {
    // U57: shorter data that does not end the source is passed over. The length is compared with
    // that of the bytes last read, since a mutable object may be the one already held.
    guard source.incremental && !source.final && (final || data.nashiLength >= source.received.bytes.count) else { return }
    source.replace(data, final: final)
}
public func CGImageSourceGetType(_ source: CGImageSource) -> CFString? { source.type }
public func CGImageSourceGetTypeID() -> CFTypeID { UInt(bitPattern: ObjectIdentifier(CGImageSource.self)) }
public func CGImageSourceGetPrimaryImageIndex(_ source: CGImageSource) -> Int {
    if let heic = source.heic { return heic.primaryIndex }
    // [primary] and U8: the primary index is zero for these non-HEIF formats.
    switch source.type {
    case "public.png", "public.jpeg", "com.compuserve.gif", "org.webmproject.webp":
        return 0
    default:
        nashiUnimplemented("CGImageSourceGetPrimaryImageIndex")
    }
}
public func CGImageSourceGetCount(_ source: CGImageSource) -> Int {
    switch source.type {
    case "public.png": return PNGAnimation(source.data)?.frames.count ?? 1
    case "public.jpeg": return 1
    case "public.heic": return source.heic?.count ?? 0
    case "com.compuserve.gif", "org.webmproject.webp": return source.animation?.count ?? 0
    default: return 0
    }
}
public func CGImageSourceGetStatus(_ source: CGImageSource) -> CGImageSourceStatus {
    guard source.type != nil else { return .statusInvalidData }
    if source.final, let heic = source.heic, heic.count == 0 { return .statusInvalidData }
    return source.final ? .statusComplete : .statusIncomplete
}
public func CGImageSourceGetStatusAtIndex(_ source: CGImageSource, _ index: Int) -> CGImageSourceStatus {
    guard let type = source.type else {
        if source.data.count >= 5 { return .statusUnknownType }
        return source.updated && !source.final ? .statusReadingHeader : .statusUnexpectedEOF
    }
    // U7 and U39: a recognized JPEG prefix, GIF or WebP with no image yet
    // still answers for index zero.
    if index == 0 && (type == "public.mpo-image" || source.animation?.count == 0) {
        return CGImageSourceGetStatus(source)
    }
    guard index >= 0 && index < CGImageSourceGetCount(source) else { return .statusInvalidData }
    return source.handedOut.contains(index) ? .statusComplete : CGImageSourceGetStatus(source)
}
// The platform type-identifier inventory recorded in memo U5.
public func CGImageSourceCopyTypeIdentifiers() -> CFArray {
    [
        "public.jpeg", "public.png", "com.compuserve.gif",
        "com.canon.tif-raw-image", "com.adobe.raw-image", "com.dxo.raw-image",
        "com.canon.cr2-raw-image", "com.canon.cr3-raw-image", "com.leafamerica.raw-image",
        "com.hasselblad.fff-raw-image", "com.hasselblad.3fr-raw-image", "com.nikon.raw-image",
        "com.nikon.nrw-raw-image", "com.nikon.nefx-raw-image", "com.pentax.raw-image",
        "com.samsung.raw-image", "com.sony.raw-image", "com.sony.sr2-raw-image",
        "com.sony.arw-raw-image", "com.sony.axr-raw-image", "com.epson.raw-image",
        "com.kodak.raw-image", "public.tiff", "public.jpeg-2000",
        "com.apple.atx", "org.khronos.astc", "org.khronos.ktx",
        "org.khronos.ktx2", "public.jpeg-xl", "org.nema.dicom",
        "public.avif", "public.avis", "public.heic",
        "public.heics", "public.heif", "com.canon.crw-raw-image",
        "com.fuji.raw-image", "com.panasonic.raw-image", "com.panasonic.rw2-raw-image",
        "com.leica.raw-image", "com.leica.rwl-raw-image", "com.konicaminolta.raw-image",
        "com.olympus.sr-raw-image", "com.olympus.or-raw-image", "com.olympus.raw-image",
        "com.phaseone.raw-image", "com.microsoft.ico", "com.microsoft.bmp",
        "com.apple.icns", "com.adobe.photoshop-image", "com.microsoft.cur",
        "com.truevision.tga-image", "com.ilm.openexr-image", "org.webmproject.webp",
        "public.radiance", "public.pbm", "public.mpo-image",
        "public.pvr", "com.microsoft.dds",
    ]
}
public func CGImageSourceCopyProperties(_ source: CGImageSource, _ options: CFDictionary?) -> CFDictionary? {
    switch source.type {
    case nil: return nil
    case "public.heic":
        guard let heic = source.heic, heic.count > 0 else { return nil }
        return [kCGImagePropertyFileSize: source.data.count, kCGImagePropertyImageCount: heic.count] as CFDictionary
    case "public.png": return sourceContainerProperties(source.data, type: "public.png") as CFDictionary
    case "public.jpeg", "public.mpo-image": return sourceContainerProperties(source.data, type: "public.jpeg") as CFDictionary
    case "com.compuserve.gif", "org.webmproject.webp":
        return source.animation?.containerProperties.map { $0 as CFDictionary }
    default: nashiUnimplemented("CGImageSourceCopyProperties")
    }
}
public func CGImageSourceCopyPropertiesAtIndex(_ source: CGImageSource, _ index: Int, _ options: CFDictionary?) -> CFDictionary? {
    guard index >= 0 && index < CGImageSourceGetCount(source) else { return nil }
    if source.type == "public.heic" {
        return HEICImage(source.data, index: Int32(index)).properties.map { $0 as CFDictionary }
    }
    if let animation = source.animation { return animation.properties(at: index) as CFDictionary }
    guard let type = source.type, type == "public.png" || type == "public.jpeg" else {
        nashiUnimplemented("CGImageSourceCopyPropertiesAtIndex")
    }
    var properties = sourceImageProperties(source.data, type: type, index: index, factor: subsampleFactor(options?.propertyValues, type: type))
    // U58: an RGB PNG that is not final yet has alpha.
    if !source.final && type == "public.png" && isOpaqueRGBPNG(source.data) {
        properties[kCGImagePropertyHasAlpha] = true
    }
    return properties as CFDictionary
}

// U29: the factor is a power of two, at most eight for JPEG.
private func subsampleFactor(_ options: PropertyValues?, type: CFString?) -> Int {
    let requested = options?[kCGImageSourceSubsampleFactor] as? Int ?? 1
    let factor = requested < 2 ? 1 : 1 << (Int.bitWidth - 1 - requested.leadingZeroBitCount)
    return type == "public.jpeg" ? min(8, factor) : factor
}
public func CGImageSourceCreateImageAtIndex(_ source: CGImageSource, _ index: Int, _ options: CFDictionary?) -> CGImage? {
    guard index >= 0 && index < CGImageSourceGetCount(source) else { return nil }
    let options = options?.propertyValues
    let shouldCache = options?[kCGImageSourceShouldCache] as? Bool ?? true
    // U29: GIF and WebP are not subsampled.
    let supportedFactor = source.animation != nil || source.type == "public.heic"
        ? 1 : subsampleFactor(options, type: source.type)
    if shouldCache, let cached = source.cached[index]?[supportedFactor] { return cached }
    // U59: a WebP has no image until its data is final.
    if !source.final && source.type == "org.webmproject.webp" { return nil }
    let image: CGImage?
    if source.type == "public.heic" {
        image = HEICImage(source.data, index: Int32(index), decode: true).image
    } else if source.type == "public.png", let animation = PNGAnimation(source.data) {
        image = animation.image(at: index)
    } else if let animation = source.animation {
        image = animation.image(at: index)
    } else if !source.final && supportedFactor == 1, let partial = partialSourceImage(source.received, type: source.type) {
        image = partial
    } else {
        image = decodeSourceImage(source.data, type: source.type, factor: supportedFactor)
            ?? (source.final && source.type == "public.jpeg" && supportedFactor == 1 ? scanlessJPEGImage(source.data) : nil)
    }
    if !source.final && image != nil { source.handedOut.insert(index) }
    if shouldCache, let image { source.cached[index, default: [:]][supportedFactor] = image }
    return image
}

func decodeSourceImage(_ data: Data, type: CFString?, factor: Int = 1, straightAlpha: Bool = false, allowTruncatedJPEG: Bool = false) -> CGImage? {
    var decoded = NashiSourcePixels()
    defer { nashi_source_free(decoded.icc) }
    let success = data.withUnsafeBytes { bytes in
        switch type {
        case "public.png": return nashi_source_png(bytes.bindMemory(to: UInt8.self).baseAddress, bytes.count, &decoded, straightAlpha ? 1 : 0, 0)
        case "public.jpeg": return nashi_source_jpeg(bytes.bindMemory(to: UInt8.self).baseAddress, bytes.count, &decoded, UInt32(factor), allowTruncatedJPEG ? 1 : 0)
        default: return Int32(0)
        }
    }
    if decoded.unsupported_profile != 0 {
        nashiUnimplemented("CGImageSourceCreateImageAtIndex: unsupported ICC profile")
    }
    guard success != 0 else { return nil }
    defer { nashi_source_free(decoded.pixels) }
    if type == "public.png" {
        let reduced = nashi_png_subsample(&decoded, factor)
        if reduced < 0 { nashiUnimplemented("CGImageSourceCreateImageAtIndex") }
        if reduced == 0 { return nil }
    }
    guard let pixels = decoded.pixels else { return nil }
    let width = Int(decoded.width), height = Int(decoded.height)
    let stride = Int(decoded.stride), depth = Int(decoded.depth)
    let data = Data(bytes: pixels, count: stride * height)
    let baseSpace: CGColorSpace?
    if let icc = decoded.icc {
        baseSpace = CGColorSpace(iccData: Data(bytes: icc, count: decoded.icc_size))
    } else {
        baseSpace = CGColorSpace(name: decoded.gray != 0 ? CGColorSpace.genericGrayGamma2_2 :
                                  decoded.cmyk != 0 ? CGColorSpace.genericCMYK :
                                  decoded.display_p3 != 0 ? CGColorSpace.displayP3 : CGColorSpace.sRGB)
    }
    guard let baseSpace else { return nil }
    let space: CGColorSpace?
    if decoded.palette_count != 0 {
        space = withUnsafeBytes(of: &decoded.palette) { bytes in
            CGColorSpace(indexedBaseSpace: baseSpace, last: Int(decoded.palette_count) - 1,
                         colorTable: bytes.bindMemory(to: UInt8.self).baseAddress!)
        }
    } else {
        space = baseSpace
    }
    guard let provider = CGDataProvider(bytes: data), let space else { return nil }
    // U24: CMYK JPEG samples have reversed decode intervals with or without an Adobe marker.
    let decode: [CGFloat] = decoded.cmyk != 0 ? [1, 0, 1, 0, 1, 0, 1, 0] : []
    return decode.withUnsafeBufferPointer { values in
        CGImage(width: width, height: height, bitsPerComponent: depth,
                bitsPerPixel: depth * Int(decoded.channels), bytesPerRow: stride,
                space: space, bitmapInfo: CGBitmapInfo(rawValue: decoded.bitmap),
                provider: provider, decode: decode.isEmpty ? nil : values.baseAddress,
                shouldInterpolate: true, intent: .defaultIntent)
    }
}

protocol ImageSourceAnimation: AnyObject {
    var count: Int { get }
    var containerProperties: PropertyValues? { get }
    func properties(at index: Int) -> PropertyValues
    func image(at index: Int) -> CGImage?
}

// A transparent RGBA canvas, or nil if it has no pixels or no memory. A small
// file can declare any screen, so the size is first asked for with calloc,
// which can fail where Data's initializers trap.
func emptySourceCanvas(width: Int, height: Int) -> Data? {
    let (pixels, overflow) = width.multipliedReportingOverflow(by: height)
    let (size, sizeOverflow) = pixels.multipliedReportingOverflow(by: 4)
    guard width > 0, height > 0, !overflow, !sizeOverflow, let memory = calloc(size, 1) else { return nil }
    defer { free(memory) }
    return Data(bytes: memory, count: size)
}

// U46–U47: a composed canvas keeps straight alpha unless it is opaque.
func sourceCanvasImage(_ canvas: Data, width: Int, height: Int, opaque: Bool) -> CGImage? {
    guard let provider = CGDataProvider(bytes: canvas), let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    let alpha: CGImageAlphaInfo = opaque ? .noneSkipLast : .last
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                   bytesPerRow: width * 4, space: space, bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue),
                   provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
}

// Shared metadata lookup for UIKit's PNG and JPEG initialization (UIImage memo U7).
package func nashiImageSourceOrientation(_ source: CGImageSource) -> UInt32 {
    if source.type == "public.heic" {
        return UInt32(HEICImage(source.data, index: 0).orientation)
    }
    return UInt32(sourceExifOrientation(source.data, type: source.type))
}

// UIImage accepts JPEGs whose scan data ends early (UIImage memo U8).
package func nashiImageSourceCreatePartialJPEG(_ source: CGImageSource) -> CGImage? {
    guard source.type == "public.jpeg" else { return nil }
    return decodeSourceImage(source.data, type: source.type, allowTruncatedJPEG: true)
}
