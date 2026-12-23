// SPDX-License-Identifier: Apache-2.0

// PNG and JPEG data for UIKit, written by ImageIO's writer (docs/spec/UIKit/UIImage.md,
// U42-U48; docs/spec/UIKit/UIGraphicsImageRenderer.md, U33 and U34).
import CoreGraphics
internal import CNashiImageCodecs
import Foundation

// The samples of a half-float extended sRGB image as 16-bit Display P3, its color samples
// still premultiplied. Components outside that gamut are clipped.
private func displayP3Raster(_ image: CGImage) -> Raster? {
    let alphaInfo = image.alphaInfo
    guard image.colorSpace?.name == CGColorSpace.extendedSRGB, image.decode == nil,
          image.bitsPerComponent == 16, image.bitsPerPixel == 64,
          image.bitmapInfo.rawValue & 0x7000 == 4096,
          alphaInfo == .premultipliedLast || alphaInfo == .noneSkipLast,
          let data = image.dataProvider?.nashiBytes else { return nil }
    var raster = Raster(width: image.width, height: image.height, colors: 3,
                        hasAlpha: alphaInfo == .premultipliedLast, premultiplied: true, depth: 16)
    raster.displayP3 = true
    for y in 0..<image.height {
        for x in 0..<image.width {
            let base = y * image.bytesPerRow + x * 8
            guard base + 8 <= data.count else { return nil }
            func component(_ index: Int) -> Double {
                let offset = base + index * 2
                return Double(Float16(bitPattern: UInt16(data[offset]) | UInt16(data[offset + 1]) << 8))
            }
            let color = CGColor.nashiConvertRGB([component(0), component(1), component(2)], fromP3: false, toP3: true)
            let start = (y * image.width + x) * 4
            for channel in 0..<3 { raster.samples[start + channel] = UInt16(Raster.scaled(color[channel], 65535)) }
            raster.samples[start + 3] = raster.hasAlpha ? UInt16(Raster.scaled(component(3), 65535)) : 65535
        }
    }
    return raster
}

// 32-bit float gray without alpha as 16-bit gray, clipped to 0...1.
private func floatGrayRaster(_ image: CGImage) -> Raster? {
    let order = image.bitmapInfo.rawValue & 0x7000
    guard image.colorSpace == CGColorSpaceCreateDeviceGray(), image.decode == nil, image.alphaInfo == .none,
          image.bitsPerComponent == 32, image.bitsPerPixel == 32, [0, 8192, 16384].contains(order),
          let data = image.dataProvider?.nashiBytes else { return nil }
    var raster = Raster(width: image.width, height: image.height, colors: 1,
                        hasAlpha: false, premultiplied: false, depth: 16)
    for y in 0..<image.height {
        for x in 0..<image.width {
            let base = y * image.bytesPerRow + x * 4
            guard base + 4 <= data.count else { return nil }
            let stored = (0..<4).reduce(UInt32(0)) { $0 << 8 | UInt32(data[base + $1]) }
            let value = Float(bitPattern: order == 8192 ? stored.byteSwapped : stored)
            let start = (y * image.width + x) * 2
            raster.samples[start] = UInt16(Raster.scaled(Double(value), 65535))
            raster.samples[start + 1] = 65535
        }
    }
    return raster
}

// Nil when the bitmap has no encoder here; a layout the writer does not know traps as `member`.
private func encodable(_ image: CGImage, _ member: String, deviceCMYK: Bool = false) -> Raster? {
    // The writer's largest side.
    guard !image.nashiIsMasked, image.width <= 65500, image.height <= 65500 else { return nil }
    if image.bitmapInfo.contains(.floatComponents) {
        return image.bitsPerComponent == 32 ? floatGrayRaster(image) : displayP3Raster(image)
    }
    return Raster(image, unsupported: member, deviceCMYK: deviceCMYK)
}

// The Exif orientation and the pixel density of 72 per inch at scale 1.
private func encodingProperties(orientation: Int, scale: CGFloat) -> [AnyHashable: Any] {
    var properties: [AnyHashable: Any] = [
        kCGImagePropertyDPIWidth: NSNumber(value: 72 * Double(scale)),
        kCGImagePropertyDPIHeight: NSNumber(value: 72 * Double(scale)),
    ]
    if orientation != 1 { properties[kCGImagePropertyOrientation] = NSNumber(value: orientation) }
    return properties
}

package func nashiPNGData(_ image: CGImage, orientation: Int, scale: CGFloat) -> Data? {
    guard var raster = encodable(image, "UIImage.pngData()"), raster.colors != 4 else { return nil }
    // A half-float image keeps its color samples premultiplied (UIGraphicsImageRenderer memo U33).
    if image.bitmapInfo.contains(.floatComponents) { raster.premultiplied = false }
    let oneBit = image.bitsPerComponent == 1 && raster.colors == 1 && !raster.hasAlpha && image.decode == nil
        && image.colorSpace?.model == .monochrome
    return encodePNG(raster, encodingProperties(orientation: orientation, scale: scale),
                     animationFrame: false, plainSRGB: true, oneBit: oneBit).map { Data($0) }
}

// JPEG has no alpha; transparency is composited over white (U34). Quality is
// clamped to 0...1, with NaN as 1 (U34), and maps linearly onto libjpeg's scale;
// below 1 the chroma is subsampled (U47).
package func nashiJPEGData(_ image: CGImage, quality: CGFloat, orientation: Int, scale: CGFloat) -> Data? {
    // An extended-range color image has not been observed.
    if image.bitmapInfo.contains(.floatComponents) && image.bitsPerComponent != 32 { return nil }
    guard var raster = encodable(image, "UIImage.jpegData(compressionQuality:)", deviceCMYK: true) else { return nil }
    if raster.hasAlpha {
        if raster.colors == 4 { return nil }
        raster.flatten(over: Array(repeating: raster.maximum, count: raster.colors))
    }
    let properties = encodingProperties(orientation: orientation, scale: scale)
    let exif = ExifImage(width: raster.width, height: raster.height,
                         srgb: raster.colors == 3 && !raster.displayP3)
    guard let segments = jpegSegments(ImageMetadata(properties), properties, exif, thumbnail: nil) else { return nil }
    let unit = quality.isNaN ? 1 : min(1, max(0, Double(quality)))
    return jpegStream(raster, quality: Int(max(1, (unit * 100).rounded())), progressive: false,
                      density: segments.density, exif: segments.exif, iptc: segments.iptc,
                      subsampled: unit < 1).map { Data($0) }
}
