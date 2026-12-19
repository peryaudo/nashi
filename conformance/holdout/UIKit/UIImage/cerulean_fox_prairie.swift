// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_cerulean_fox_prairie(_ r: Recorder) {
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
    for translucent in [false,true] {
     let image = UIImage(cgImage: bitmap(48,32,translucent))
     guard let data = image.pngData() else { r.record("nil_\(translucent)", true); continue }
     let b = Array(data)
     var offset = 8
     var chunks = [String]()
     while offset + 12 <= b.count {
      let length = b[offset..<offset+4].reduce(0) { $0*256+Int($1) }
      guard length <= b.count-offset-12 else { break }
      chunks.append(String(decoding: b[offset+4..<offset+8], as: UTF8.self))
      offset += length+12
     }
     r.record("header_\(translucent)", Array(b.prefix(29)))
     r.record("chunks_\(translucent)", chunks)
     r.record("repeat_\(translucent)", data == image.pngData())
    }
}
