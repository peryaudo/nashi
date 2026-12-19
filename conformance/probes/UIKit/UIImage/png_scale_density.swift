// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_png_scale_density(_ r: Recorder) {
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
    func density(_ data: Data) -> [Int] {
        let bytes = Array(data)
        func uint32(_ i: Int) -> Int {
            bytes[i..<i+4].reduce(0) { $0*256+Int($1) }
        }
        var offset = 8
        while offset+12 <= bytes.count {
            let length = uint32(offset)
            guard length <= bytes.count-offset-12 else { break }
            if length == 9, Array(bytes[offset+4..<offset+8]) == [112,72,89,115] {
                return [uint32(offset+8), uint32(offset+12), Int(bytes[offset+16])]
            }
            offset += length+12
        }
        return []
    }
    let cg = bitmap()
    for scale: CGFloat in [1,2] {
        let image = UIImage(cgImage: cg, scale: scale, orientation: .up)
        if let data = image.pngData() {
            r.record("density_\(scale)", density(data))
            r.record("dimensions_\(scale)", Array(data[16..<24]))
        } else { r.record("nil_\(scale)", true) }
    }
}
