// SPDX-License-Identifier: Apache-2.0

internal import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

private enum TintedImagesKept {
    private struct Entry {
        weak var source: CGImage?
        let tint: [CGFloat]
        let image: CGImage
        let cost: Int
    }

    private static let kept = Mutex<(images: [Entry], bytes: Int)>(([], 0))
    private static let capacity = 16 << 20
    private static let entries = 128

    static func image(_ source: CGImage, tint: [CGFloat], render: () -> CGImage) -> CGImage {
        let provider = source.croppedBits?.provider ?? source.dataProvider
        guard provider?.hasFixedBytes == true, source.maskState == nil, source.decode == nil,
              source.width <= capacity / 4 / source.height else {
            return render()
        }
        if let found = kept.withLock({ cache -> CGImage? in
            guard let index = cache.images.lastIndex(where: { $0.source === source && $0.tint == tint }) else { return nil }
            let entry = cache.images.remove(at: index)
            cache.images.append(entry)
            return entry.image
        }) { return found }

        let image = render()
        let cost = image.bytesPerRow * image.height
        kept.withLock { cache in
            if let index = cache.images.lastIndex(where: { $0.source === source && $0.tint == tint }) {
                cache.bytes -= cache.images.remove(at: index).cost
            }
            cache.images.append(Entry(source: source, tint: tint, image: image, cost: cost))
            cache.bytes += cost
            while cache.bytes > capacity || cache.images.count > entries {
                cache.bytes -= cache.images.removeFirst().cost
            }
        }
        return image
    }
}

// UIKit/UIImageView.md Q24, Q28: the tint replaces the color of each pixel and
// its alpha multiplies the image's.
package func nashiTintedImage(_ image: CGImage, color: CGColor) -> CGImage {
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let tint = color.converted(to: space, intent: .defaultIntent, options: nil)?.components,
          tint.count == 4, tint.allSatisfy(\.isFinite) else {
        nashiUnimplemented("UIImage.tintColor rendering")
    }
    return TintedImagesKept.image(image, tint: tint) {
        renderTintedImage(image, tint: tint, space: space)
    }
}

private func renderTintedImage(_ image: CGImage, tint: [CGFloat], space: CGColorSpace) -> CGImage {
    let width = image.width, height = image.height
    guard let bitmap = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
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
    guard let provider = CGDataProvider(bytes: Data(bytes)),
          let tinted = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                               bytesPerRow: width * 4, space: space,
                               bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                               provider: provider, decode: nil,
                               shouldInterpolate: image.shouldInterpolate, intent: image.renderingIntent) else {
        nashiUnimplemented("UIImage.tintColor rendering")
    }
    return tinted
}
