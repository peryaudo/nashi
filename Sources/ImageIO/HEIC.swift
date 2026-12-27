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
    private let read: NashiHEICImage
    let orientation: Int
    private let index: Int32

    init(_ data: Data, index: Int32 = -1, decode: Bool = false) {
        self.index = index
        var result = NashiHEICImage()
        data.withUnsafeBytes {
            nashi_heif_read($0.baseAddress, $0.count, index, decode ? 1 : 0, &result)
        }
        read = result
        orientation = result.width > 0 ? HEICOrientation.read(from: data, item: result.item_id) : 1
    }

    deinit {
        nashi_source_free(read.icc)
        nashi_source_free(read.pixels)
    }

    var count: Int { Int(read.count) }
    var primaryIndex: Int { Int(read.primary) }
    private var width: Int { Int(orientation >= 5 ? read.height : read.width) }
    private var height: Int { Int(orientation >= 5 ? read.width : read.height) }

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
            kCGImagePropertyPixelWidth: width,
            kCGImagePropertyPixelHeight: height,
            kCGImagePropertyColorModel: kCGImagePropertyColorModelRGB,
            kCGImagePropertyOrientation: orientation,
        ]
        if read.depth > 0 { values[kCGImagePropertyDepth] = Int(read.depth) }
        if read.alpha != 0 { values[kCGImagePropertyHasAlpha] = true }
        if index == read.primary { values[kCGImagePropertyPrimaryImage] = 1 }
        if let profile = read.icc,
           let name = embeddedProfileName(UnsafeBufferPointer(
               start: profile.assumingMemoryBound(to: UInt8.self), count: read.icc_size)) {
            values[kCGImagePropertyProfileName] = name
        } else {
            switch colorSpace?.rasterSpaceName {
            case CGColorSpace.sRGB: values[kCGImagePropertyProfileName] = "sRGB IEC61966-2.1"
            case CGColorSpace.displayP3: values[kCGImagePropertyProfileName] = "Display P3"
            default: break
            }
        }
        return values
    }

    var image: CGImage? {
        guard let pixels = read.pixels, let space = colorSpace,
              let provider = CGDataProvider(bytes: storedPixels(pixels)) else {
            return nil
        }
        let packed = read.packed_rgb10 != 0
        let alpha: CGImageAlphaInfo = read.alpha == 0 ? (packed ? .noneSkipFirst : .noneSkipLast) :
            read.premultiplied == 0 ? .last : .premultipliedLast
        var bitmap = CGBitmapInfo(rawValue: alpha.rawValue)
        if packed {
            bitmap.formUnion(CGBitmapInfo(rawValue: CGImagePixelFormatInfo.RGB101010.rawValue))
            bitmap.insert(.byteOrder32Little)
        }
        return CGImage(width: width, height: height,
                       bitsPerComponent: packed ? 10 : 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: space, bitmapInfo: bitmap, provider: provider,
                       decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    // libheif applies both the clean aperture and orientation. Reverse the latter
    // so the CGImage keeps the cropped pixels in their stored orientation.
    private func storedPixels(_ pixels: UnsafeRawPointer) -> Data {
        let size = read.stride * Int(read.height)
        guard orientation != 1 else { return Data(bytes: pixels, count: size) }
        var result = Data(count: size)
        let width = width, height = height
        result.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
            guard let target = bytes.baseAddress else { return }
            for y in 0..<height {
                for x in 0..<width {
                    let source: (x: Int, y: Int)
                    switch orientation {
                    case 2: source = (width - 1 - x, y)
                    case 3: source = (width - 1 - x, height - 1 - y)
                    case 4: source = (x, height - 1 - y)
                    case 5: source = (y, x)
                    case 6: source = (height - 1 - y, x)
                    case 7: source = (height - 1 - y, width - 1 - x)
                    case 8: source = (y, width - 1 - x)
                    default: source = (x, y)
                    }
                    target.advanced(by: (y * width + x) * 4).copyMemory(
                        from: pixels.advanced(by: source.y * read.stride + source.x * 4), byteCount: 4)
                }
            }
        }
        return result
    }
}
