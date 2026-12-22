// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_dimmed_tint_components(_ r: Recorder) {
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
        ("red", 1, 0, 0, 1), ("green", 0, 1, 0, 1), ("blue", 0, 0, 1, 1),
        ("white", 1, 1, 1, 1), ("black", 0, 0, 0, 1), ("mixed", 0.9, 0.5, 0.1, 1)
    ]
    let template = make(8, 8) { _, _ in [255, 255, 255, 255] }.withRenderingMode(.alwaysTemplate)
    for (key, red, green, blue, alpha) in colors {
        let v = UIImageView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
        v.image = template
        v.tintColor = UIColor(red: red, green: green, blue: blue, alpha: alpha)
        v.tintAdjustmentMode = .dimmed
        var readRed: CGFloat = 0, readGreen: CGFloat = 0, readBlue: CGFloat = 0, readAlpha: CGFloat = 0
        let converted = v.tintColor.getRed(&readRed, green: &readGreen, blue: &readBlue, alpha: &readAlpha)
        r.record(key + "_rgba", converted ? [readRed, readGreen, readBlue, readAlpha].map { Double($0) } : [])
    }
}
