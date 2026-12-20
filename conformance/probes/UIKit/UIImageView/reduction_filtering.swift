// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_reduction_filtering(_ r: Recorder) {
    let row: [UInt8] = (0..<32).flatMap { x -> [UInt8] in
        let gray: UInt8 = x % 4 == 0 ? 255 : 0
        return [gray, gray, gray, 255]
    }
    let bytes = Array(repeating: row, count: 32).flatMap { $0 }
    for interpolate in [false, true] {
        let cg = CGImage(width: 32, height: 32, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: 128, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        let image = UIImage(cgImage: cg)
        for width in [8, 11] {
            let size = CGSize(width: width, height: width)
            let v = UIImageView(frame: CGRect(origin: .zero, size: size))
            v.image = image
            v.contentMode = .scaleToFill
            // At 4:1, the filter footprint contains a white column but the nearest
            // two columns to each destination pixel center are both black.
            let points = (1..<(width - 1)).map { CGPoint(x: $0, y: width / 2) }
            let key = (interpolate ? "interpolate_" : "noInterpolation_") + String(width)
            r.samples(key, v, size: size, points: points)
        }
    }
}
