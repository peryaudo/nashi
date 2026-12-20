// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_reduction_impulse_fractional(_ r: Recorder) {
    let size = CGSize(width: 11, height: 11)
    let points = (0..<11).map { CGPoint(x: $0, y: 5) }
    for interpolate in [false, true] {
        for column in 0..<32 {
            let row: [UInt8] = (0..<32).flatMap { x -> [UInt8] in
                let gray: UInt8 = x == column ? 255 : 0
                return [gray, gray, gray, 255]
            }
            let bytes = Array(repeating: row, count: 32).flatMap { $0 }
            let cg = CGImage(width: 32, height: 32, bitsPerComponent: 8, bitsPerPixel: 32,
                             bytesPerRow: 128, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                             bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                             provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                             shouldInterpolate: interpolate, intent: .defaultIntent)!
            let v = UIImageView(frame: CGRect(origin: .zero, size: size))
            v.image = UIImage(cgImage: cg)
            v.contentMode = .scaleToFill
            let key = (interpolate ? "interpolate_" : "noInterpolation_") + String(column)
            r.samples(key, v, size: size, points: points)
        }
    }
}
