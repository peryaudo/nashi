// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_color_extended_linear_rgb(_ r: Recorder) {
    let source = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)!
    let values: [[CGFloat]] = [[0.02, 0.18, 0.73, 0.61], [-0.3, 0.4, 1.4, 0.7], [1.5, -0.2, 0.3, 0.8]]
    let destinations = [("deviceRGB", CGColorSpaceCreateDeviceRGB()),
                        ("deviceGray", CGColorSpaceCreateDeviceGray()),
                        ("sRGB", CGColorSpace(name: CGColorSpace.sRGB)!)]
    for (key, destination) in destinations {
        var pixels: [[[Int]]] = []
        for value in values {
            let c = CGContext(data: nil, width: 16, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: destination, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let color = CGColor(colorSpace: source, components: value)!
            c.setFillColor(color)
            c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
            c.setFillColor(red: value[0], green: value[1], blue: value[2], alpha: value[3])
            c.fill(CGRect(x: 8, y: 0, width: 8, height: 8))
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            let pixelBytes = c.bitsPerPixel / 8
            pixels.append([4, 12].map { x in
                let offset = 4 * c.bytesPerRow + x * pixelBytes
                return (0..<pixelBytes).map { Int(bytes[offset + $0]) }
            })
            withExtendedLifetime(c) {}
        }
        r.record(key, pixels)
    }
}
