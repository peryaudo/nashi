// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_copper_meadow_lantern(_ r: Recorder) {
    func make(_ w: Int, _ h: Int, scale: CGFloat = 1, interpolate: Bool = false,
              _ color: (Int, Int) -> [UInt8]) -> UIImage {
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w { bytes += color(x, y) }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: .up)
    }
    let colors: [(String, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        ("cyan", 0, 1, 1, 1), ("magenta", 1, 0, 1, 1), ("yellow", 1, 1, 0, 1),
        ("olive", 0.4, 0.6, 0.2, 1), ("sheer", 0.7, 0.1, 0.3, 0.8)
    ]
    let template = make(8, 8) { _, _ in [255, 255, 255, 255] }.withRenderingMode(.alwaysTemplate)
    for (key, red, green, blue, alpha) in colors {
        let v = UIImageView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
        v.image = template
        v.tintColor = UIColor(red: red, green: green, blue: blue, alpha: alpha)
        v.tintAdjustmentMode = .dimmed
        r.samples(key, v, size: CGSize(width: 8, height: 8), points: [CGPoint(x: 4, y: 4)])
    }
}
