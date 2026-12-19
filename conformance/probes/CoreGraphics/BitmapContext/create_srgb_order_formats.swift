// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_create_srgb_order_formats(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let orderOptions: [UInt32] = [0, 4096, 8192, 12288, 16384]
    for order in orderOptions {
        for alpha in CGImageAlphaInfo.allCases {
            let key = String(order) + "." + String(alpha.rawValue)
            let c = CGContext(data: nil, width: 16, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: order | alpha.rawValue)
            r.record(key + ".created", c != nil)
            guard let c else { continue }
            r.record(key + ".bitsPerPixel", c.bitsPerPixel)
            r.record(key + ".stride", c.bytesPerRow)
            r.record(key + ".alphaInfo", c.alphaInfo.rawValue)
            r.record(key + ".bitmapInfo", c.bitmapInfo.rawValue)
            c.setFillColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
            c.setFillColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 0.4)
            c.fill(CGRect(x: 8, y: 0, width: 8, height: 8))
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            let pixelBytes = c.bitsPerPixel / 8
            let pixels = [4, 12].map { x in
                let offset = 4 * c.bytesPerRow + x * pixelBytes
                return (0..<pixelBytes).map { Int(bytes[offset + $0]) }
            }
            r.record(key + ".pixels", pixels)
            withExtendedLifetime(c) {}
        }
    }
}
