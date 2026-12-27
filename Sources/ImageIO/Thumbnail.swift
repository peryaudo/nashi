// SPDX-License-Identifier: Apache-2.0
// Thumbnails made from the full image (ImageSource memo U33–U37 and U64).
import CoreGraphics
internal import FoundationEssentials

public func CGImageSourceCreateThumbnailAtIndex(_ source: CGImageSource, _ index: Int, _ options: CFDictionary?) -> CGImage? {
    guard index >= 0 && index < CGImageSourceGetCount(source) else { return nil }
    let requested = options
    let options = options?.propertyValues
    let always = options?[kCGImageSourceCreateThumbnailFromImageAlways] as? Bool
    let ifAbsent = options?[kCGImageSourceCreateThumbnailFromImageIfAbsent] as? Bool
    let limit = thumbnailLimit(options?[kCGImageSourceThumbnailMaxPixelSize])
    // U64: a limit with both ways of making a thumbnail turned off gives none.
    if limit != nil && always == false && ifAbsent == false { return nil }
    // A thumbnail needs pixels to be made from.
    guard let image = CGImageSourceCreateImageAtIndex(source, index, requested),
          image.dataProvider?.nashiBytes != nil else { return nil }

    var width = Double(image.width), height = Double(image.height)
    var orientation = 1
    var reshaped = false
    if options?[kCGImageSourceCreateThumbnailWithTransform] as? Bool == true,
       let type = CGImageSourceGetType(source), ["public.png", "public.jpeg", "public.heic"].contains(type),
       let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil)?.propertyValues {
        orientation = properties[kCGImagePropertyOrientation] as? Int ?? 1
        if let x = properties[kCGImagePropertyDPIWidth] as? Double,
           let y = properties[kCGImagePropertyDPIHeight] as? Double, x > 0, y > 0, x != y {
            // The denser axis shrinks.
            if x < y { height *= x / y } else { width *= y / x }
            reshaped = true
        }
    }
    // U37: a full-size image that was asked for always is the image itself.
    if always == true && limit == nil && orientation == 1 && !reshaped { return image }
    if let limit, max(width, height) > limit {
        let scale = limit / max(width, height)
        width *= scale
        height *= scale
    }
    return renderedThumbnail(image, width: max(1, Int(width.rounded())), height: max(1, Int(height.rounded())),
                             orientation: orientation)
}

/// The maximum pixel size in whole pixels; anything but a finite number of at least one sets none.
private func thumbnailLimit(_ value: Any?) -> Double? {
    let number: Double
    switch value {
    case let value as Int: number = Double(value)
    case let value as Double: number = value
    case let value as CGFloat: number = Double(value)
    case let value as Float: number = Double(value)
    default: return nil
    }
    return number.isFinite && number >= 1 ? number.rounded(.down) : nil
}

/// The image drawn at `width` by `height` in 8-bit sRGB, then turned upright.
private func renderedThumbnail(_ image: CGImage, width: Int, height: Int, orientation: Int) -> CGImage? {
    let opaque = [CGImageAlphaInfo.none, .noneSkipFirst, .noneSkipLast].contains(image.alphaInfo)
    let alpha: CGImageAlphaInfo = opaque ? .noneSkipFirst : .premultipliedFirst
    let turned = (5...8).contains(orientation)
    let shownWidth = turned ? height : width, shownHeight = turned ? width : height
    // U37: rows are padded to 16 bytes.
    let stride = (shownWidth * 4 + 15) & ~15
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: width * 4, space: space, bitmapInfo: alpha.rawValue),
          let memory = context.data else { return nil }
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let stored = memory.assumingMemoryBound(to: UInt32.self)
    var pixels = Data(count: stride * shownHeight)
    pixels.withUnsafeMutableBytes { bytes in
        for y in 0..<shownHeight {
            for x in 0..<shownWidth {
                let right = width - 1, bottom = height - 1
                let (column, row): (Int, Int)
                switch orientation {
                case 2: (column, row) = (right - x, y)
                case 3: (column, row) = (right - x, bottom - y)
                case 4: (column, row) = (x, bottom - y)
                case 5: (column, row) = (y, x)
                case 6: (column, row) = (y, bottom - x)
                case 7: (column, row) = (right - y, bottom - x)
                case 8: (column, row) = (right - y, x)
                default: (column, row) = (x, y)
                }
                bytes.storeBytes(of: stored[row * width + column], toByteOffset: y * stride + x * 4, as: UInt32.self)
            }
        }
    }
    guard let provider = CGDataProvider(bytes: pixels) else { return nil }
    return CGImage(width: shownWidth, height: shownHeight, bitsPerComponent: 8, bitsPerPixel: 32,
                   bytesPerRow: stride, space: space, bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue),
                   provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
}
