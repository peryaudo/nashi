// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_fractional_filtering(_ r: Recorder) {
    let row: [UInt8] = (0..<8).flatMap { x -> [UInt8] in
        let gray: UInt8 = x < 3 ? 0 : 255
        return [gray, gray, gray, 255]
    }
    let bytes = Array(repeating: row, count: 8).flatMap { $0 }
    let size = CGSize(width: 19, height: 19)
    let points = (3...11).map { CGPoint(x: $0, y: 9) }
    for interpolate in [false, true] {
        let cg = CGImage(width: 8, height: 8, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: 32, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        let v = UIImageView(frame: CGRect(origin: .zero, size: size))
        v.image = UIImage(cgImage: cg)
        v.contentMode = .scaleToFill
        // The source boundary at x=3 maps to x=7.125, inside the drawn bitmap.
        r.samples(interpolate ? "interpolate" : "noInterpolation", v, size: size, points: points)
    }
}
