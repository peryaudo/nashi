// SPDX-License-Identifier: Apache-2.0

// PNG and JPEG data for UIKit (docs/spec/UIKit/UIGraphicsImageRenderer.md, U33 and U34).
import CoreGraphics
internal import CNashiImageCodecs
import FoundationEssentials
import Glibc

// Premultiplied samples of an 8-bit sRGB, device RGB or gray image.
private struct BitmapSamples {
    var color: [UInt8] = []
    var alpha: [UInt8]?
    let channels: Int

    init?(_ image: CGImage) {
        guard !image.nashiIsMasked, let space = image.colorSpace, let data = image.dataProvider?.data, image.decode == nil,
              image.bitsPerComponent == 8, !image.bitmapInfo.contains(.floatComponents) else { return nil }
        let kind = image.alphaInfo.rawValue
        let order = image.bitmapInfo.rawValue & 0x7000
        let gray = space.name == CGColorSpace.genericGrayGamma2_2 || space == CGColorSpaceCreateDeviceGray()
        let rgb = space.name == CGColorSpace.sRGB || space == CGColorSpaceCreateDeviceRGB()
        let hasAlpha = kind == 1 || kind == 2
        let offsets: [Int]
        let alphaOffset: Int
        if rgb && image.bitsPerPixel == 32 && [1, 2, 5, 6].contains(kind) && (order == 0 || order == 8192 || order == 16384) {
            let first = kind == 2 || kind == 6
            let stored = first ? [1, 2, 3] : [0, 1, 2]
            let storedAlpha = first ? 0 : 3
            offsets = order == 8192 ? stored.map { 3 - $0 } : stored
            alphaOffset = order == 8192 ? 3 - storedAlpha : storedAlpha
        } else if gray && order == 0 && image.bitsPerPixel == (hasAlpha ? 16 : 8) && (kind == 0 || kind == 1) {
            offsets = [0]
            alphaOffset = 1
        } else {
            return nil
        }
        channels = offsets.count
        let pixelBytes = image.bitsPerPixel / 8
        color.reserveCapacity(image.width * image.height * channels)
        var opacity: [UInt8] = []
        for y in 0..<image.height {
            for x in 0..<image.width {
                let base = y * image.bytesPerRow + x * pixelBytes
                guard base + pixelBytes <= data.count else { return nil }
                for offset in offsets { color.append(data[base + offset]) }
                if hasAlpha { opacity.append(data[base + alphaOffset]) }
            }
        }
        alpha = hasAlpha ? opacity : nil
    }
}

private func encodedData(_ bytes: UnsafeMutablePointer<UInt8>?, _ size: Int) -> Data? {
    guard let bytes else { return nil }
    defer { free(bytes) }
    return Data(bytes: bytes, count: size)
}

// A half-float extended sRGB image becomes 16-bit Display P3 whose color
// samples stay premultiplied (UIGraphicsImageRenderer memo U33). Components
// outside that gamut are clipped.
private func displayP3PNGData(_ image: CGImage) -> Data? {
    let alphaInfo = image.alphaInfo
    guard !image.nashiIsMasked, image.colorSpace?.name == CGColorSpace.extendedSRGB, image.decode == nil,
          image.bitsPerComponent == 16, image.bitsPerPixel == 64,
          image.bitmapInfo.contains(.floatComponents), image.bitmapInfo.rawValue & 0x7000 == 4096,
          alphaInfo == .premultipliedLast || alphaInfo == .noneSkipLast,
          let data = image.dataProvider?.data else { return nil }
    let channels = alphaInfo == .premultipliedLast ? 4 : 3
    var pixels: [UInt8] = []
    pixels.reserveCapacity(image.width * image.height * channels * 2)
    func append(_ value: Double) {
        let sample = UInt16((value.isNaN ? 0 : min(1, max(0, value))) * 65535 + 0.5)
        pixels.append(UInt8(sample >> 8))
        pixels.append(UInt8(sample & 255))
    }
    for y in 0..<image.height {
        for x in 0..<image.width {
            let base = y * image.bytesPerRow + x * 8
            guard base + 8 <= data.count else { return nil }
            func component(_ index: Int) -> Double {
                let offset = base + index * 2
                return Double(Float16(bitPattern: UInt16(data[offset]) | UInt16(data[offset + 1]) << 8))
            }
            let color = CGColor.nashiConvertRGB([component(0), component(1), component(2)], fromP3: false, toP3: true)
            color.forEach(append)
            if channels == 4 { append(component(3)) }
        }
    }
    var size = 0
    let bytes = nashi_encode_png(pixels, image.width, image.height, UInt32(channels), 16, 1, &size)
    return encodedData(bytes, size)
}

// Nil when the bitmap format has no encoder here.
package func nashiPNGData(_ image: CGImage) -> Data? {
    if image.bitmapInfo.contains(.floatComponents) { return displayP3PNGData(image) }
    guard let samples = BitmapSamples(image) else { return nil }
    var pixels = samples.color
    var channels = samples.channels
    if let alpha = samples.alpha {
        pixels = []
        pixels.reserveCapacity(alpha.count * (channels + 1))
        for (index, a) in alpha.enumerated() {
            for channel in 0..<channels {
                let value = Int(samples.color[index * channels + channel])
                pixels.append(a == 0 ? 0 : UInt8(min(255, (value * 255 + Int(a) / 2) / Int(a))))
            }
            pixels.append(a)
        }
        channels += 1
    }
    var size = 0
    let bytes = nashi_encode_png(pixels, image.width, image.height, UInt32(channels), 8, 0, &size)
    return encodedData(bytes, size)
}

// JPEG has no alpha; transparency is composited over white (U34). Quality is
// clamped to 0...1, with NaN as 1 (U34), and maps linearly onto libjpeg's scale.
package func nashiJPEGData(_ image: CGImage, quality: CGFloat) -> Data? {
    guard let samples = BitmapSamples(image) else { return nil }
    var pixels = samples.color
    if let alpha = samples.alpha {
        for (index, a) in alpha.enumerated() {
            for channel in 0..<samples.channels {
                let offset = index * samples.channels + channel
                pixels[offset] = UInt8(min(255, Int(pixels[offset]) + 255 - Int(a)))
            }
        }
    }
    let unit = quality.isNaN ? 1 : min(1, max(0, Double(quality)))
    var size = 0
    let bytes = nashi_encode_jpeg(pixels, image.width, image.height, UInt32(samples.channels),
                                  Int32(max(1, (unit * 100).rounded())), unit == 1 ? 1 : 0, &size)
    return encodedData(bytes, size)
}
