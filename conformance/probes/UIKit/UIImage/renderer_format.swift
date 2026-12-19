// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_renderer_format(_ r: Recorder) {
    func bitmap(_ w: Int = 40, _ h: Int = 24, _ translucent: Bool = false) -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255],
                                 translucent ? [90, 50, 10, 128] : [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<h {
            for x in 0..<w { bytes += colors[(y < h/2 ? 0 : 2) + (x < w/2 ? 0 : 1)] }
        }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    for scale: CGFloat in [1,2] {
     for translucent in [false,true] {
      let image = UIImage(cgImage: bitmap(40,24,translucent), scale: scale, orientation: .up)
      let f = image.imageRendererFormat
      r.record("format_\(scale)_\(translucent)", [Double(f.scale),f.opaque ? 1 : 0,Double(f.preferredRange.rawValue),Double(f.bounds.width),Double(f.bounds.height)])
      r.record("identity_\(scale)_\(translucent)", f === image.imageRendererFormat)
     }
    }
}
