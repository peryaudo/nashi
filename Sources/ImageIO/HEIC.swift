// SPDX-License-Identifier: Apache-2.0
internal import CNashiImageCodecs
import CoreGraphics
internal import FoundationEssentials
internal import NashiRuntime

func recognizesHEIC(_ data: Data) -> Bool {
    guard data.count >= 12, data.dropFirst(4).starts(with: "ftyp".utf8) else { return false }
    let major = data.dropFirst(8).prefix(4)
    func isHEVCStill(_ brand: Data.SubSequence) -> Bool {
        brand.elementsEqual("heic".utf8) || brand.elementsEqual("heix".utf8)
    }
    guard isHEVCStill(major) || major.elementsEqual("mif1".utf8) else { return false }
    if !isHEVCStill(major) {
        let size = data.prefix(4).reduce(0) { $0 << 8 | Int($1) }
        let compatible = data.prefix(size == 0 ? data.count : size)
        let offsets = stride(from: 16, through: compatible.count - 4, by: 4)
        guard offsets.contains(where: { isHEVCStill(compatible.dropFirst($0).prefix(4)) }) else { return false }
    }
    guard nashi_heif_present() != 0 else {
        nashiUnimplemented("CGImageSource: HEIC needs libheif, which this build did not find")
    }
    return true
}

final class HEICImage {
    private var read = NashiHEICImage()

    init(_ data: Data, index: Int32 = -1, decode: Bool = false) {
        data.withUnsafeBytes {
            nashi_heif_read($0.baseAddress, $0.count, index, decode ? 1 : 0, &read)
        }
    }

    deinit {
        nashi_source_free(read.exif)
        nashi_source_free(read.icc)
        nashi_source_free(read.pixels)
    }

    var count: Int { Int(read.count) }
    var primaryIndex: Int { Int(read.primary) }

    var orientation: Int? {
        guard let exif = read.exif, read.exif_size >= 4 else { return nil }
        let bytes = UnsafeRawBufferPointer(start: exif, count: read.exif_size)
        let offset = bytes.prefix(4).reduce(0) { $0 << 8 | Int($1) }
        guard offset <= bytes.count - 4 else { return nil }
        return TIFFStructure(Array(bytes.dropFirst(4 + offset)))?.orientation
    }

    private var colorSpace: CGColorSpace? {
        if let profile = read.icc,
           let space = CGColorSpace(iccData: Data(bytes: profile, count: read.icc_size)),
           space.model == .rgb {
            return space
        }
        let name: CFString
        // NCLX values are H.273 color primaries and transfer characteristics.
        switch (read.primaries, read.transfer) {
        case (12, 8): name = CGColorSpace.linearDisplayP3
        case (12, 16): name = CGColorSpace.displayP3_PQ
        case (12, 18): name = CGColorSpace.displayP3_HLG
        case (12, _): name = CGColorSpace.displayP3
        case (9, 13): name = CGColorSpace.itur_2020_sRGBGamma
        case (9, 16): name = CGColorSpace.itur_2020_PQ
        case (9, 18): name = CGColorSpace.itur_2020_HLG
        case (9, _): name = CGColorSpace.itur_2020
        case (1, 1): name = CGColorSpace.itur_709
        case (1, 8): name = CGColorSpace.linearSRGB
        default: name = CGColorSpace.sRGB
        }
        return CGColorSpace(name: name)
    }

    var properties: PropertyValues? {
        guard read.width > 0, read.height > 0 else { return nil }
        var values: PropertyValues = [
            kCGImagePropertyPixelWidth: Int(read.width),
            kCGImagePropertyPixelHeight: Int(read.height),
            kCGImagePropertyColorModel: kCGImagePropertyColorModelRGB,
            kCGImagePropertyHasAlpha: read.alpha != 0,
        ]
        if read.depth > 0 { values[kCGImagePropertyDepth] = Int(read.depth) }
        values[kCGImagePropertyOrientation] = orientation
        values[kCGImagePropertyNamedColorSpace] = colorSpace?.name
        return values
    }

    var image: CGImage? {
        guard let pixels = read.pixels, let space = colorSpace,
              let provider = CGDataProvider(bytes: Data(bytes: pixels, count: read.stride * Int(read.height))) else {
            return nil
        }
        let alpha: CGImageAlphaInfo = read.alpha == 0 ? .noneSkipLast :
            read.premultiplied == 0 ? .last : .premultipliedLast
        return CGImage(width: Int(read.width), height: Int(read.height),
                       bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: read.stride,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue), provider: provider,
                       decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
