// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

// The image's size in pixels of the scale of 3, then x, y, width and height of the pixels with any
// alpha, from the image's top left corner. The canvas is 30 pixels wider on every side than the image.
@MainActor
private func extent(_ image: UIImage) -> [Int] {
    let margin = 30
    let imageWidth = Int((image.size.width * 3).rounded()), imageHeight = Int((image.size.height * 3).rounded())
    let width = imageWidth + 2 * margin, height = imageHeight + 2 * margin
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 3, y: -3)
        UIGraphicsPushContext(context)
        image.withTintColor(.black, renderingMode: .alwaysOriginal)
            .draw(at: CGPoint(x: CGFloat(margin) / 3, y: CGFloat(margin) / 3))
        UIGraphicsPopContext()
        return true
    }
    var left = width, top = height, right = -1, bottom = -1
    if drawn {
        for y in 0..<height {
            for x in 0..<width where bytes[(y * width + x) * 4 + 3] != 0 {
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
            }
        }
    }
    guard right >= 0 else { return [imageWidth, imageHeight] }
    return [imageWidth, imageHeight, left - margin, top - margin, right - left + 1, bottom - top + 1]
}

@MainActor
func probe_UIKit_SymbolLookup_drawn_box_thumb_sparkle(_ r: Recorder) {
    let names: [String] = [
        "sparkle", "arrow.clockwise.circle.fill", "text.justify.left", "hand.thumbsup.fill",
        "hand.thumbsdown.fill"]
    for name in names {
        var rows: [[Int]] = []
        for p in [17, 34, 100] as [CGFloat] {
            let c = UIImage.SymbolConfiguration(pointSize: p, weight: .regular, scale: .medium)
            guard let image = UIImage(systemName: name, withConfiguration: c) else {
                rows.append([])
                continue
            }
            rows.append(extent(image))
        }
        r.record(name, rows)
    }
}
