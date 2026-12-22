// SPDX-License-Identifier: Apache-2.0

internal import FoundationEssentials
internal import NashiRuntime

// UIKit/UIImageView.md Q24, Q28: the tint replaces the color of each pixel and
// its alpha multiplies the image's.
package func nashiTintedImage(_ image: CGImage, color: CGColor) -> CGImage {
    let width = image.width, height = image.height
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let tint = color.converted(to: space, intent: .defaultIntent, options: nil)?.components,
          tint.count == 4, tint.allSatisfy(\.isFinite),
          let bitmap = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                 bytesPerRow: width * 4, space: space,
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        nashiUnimplemented("UIImage.tintColor rendering")
    }
    bitmap.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    guard let data = bitmap.data else { nashiUnimplemented("UIImage.tintColor rendering") }
    var bytes = [UInt8](UnsafeRawBufferPointer(start: data, count: width * height * 4))
    let premultiplied = (0..<3).map { min(max(tint[$0], 0), 1) * min(max(tint[3], 0), 1) }
    let alpha = min(max(tint[3], 0), 1)
    for pixel in stride(from: 0, to: bytes.count, by: 4) {
        let coverage = CGFloat(bytes[pixel + 3])
        for channel in 0..<3 { bytes[pixel + channel] = UInt8((premultiplied[channel] * coverage).rounded()) }
        bytes[pixel + 3] = UInt8((alpha * coverage).rounded())
    }
    guard let provider = CGDataProvider(data: Data(bytes) as CFData),
          let tinted = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                               bytesPerRow: width * 4, space: space,
                               bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                               provider: provider, decode: nil,
                               shouldInterpolate: image.shouldInterpolate, intent: image.renderingIntent) else {
        nashiUnimplemented("UIImage.tintColor rendering")
    }
    return tinted
}
