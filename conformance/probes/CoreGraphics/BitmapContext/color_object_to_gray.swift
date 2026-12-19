// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_color_object_to_gray(_ r: Recorder) {
    let rgbSpaces = [("deviceRGB", CGColorSpaceCreateDeviceRGB()),
                     ("sRGB", CGColorSpace(name: CGColorSpace.sRGB)!)]
    let graySpaces = [("deviceGray", CGColorSpaceCreateDeviceGray()),
                      ("gammaGray", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!)]
    let rgbValues: [[CGFloat]] = [[0.9, 0.2, 0.4, 0.6], [0.1, 0.8, 0.3, 0.6], [0.03, 0.18, 0.5, 1]]
    let grayValues: [[CGFloat]] = [[0.03, 0.6], [0.18, 0.7], [0.5, 1]]
    for (key, space) in rgbSpaces + graySpaces {
        let values = rgbSpaces.contains { $0.0 == key } ? rgbValues : grayValues
        var pixels: [[Int]] = []
        for value in values {
            let c = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let color = CGColor(colorSpace: space, components: value)!
            c.setFillColor(color)
            c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            let pixelBytes = c.bitsPerPixel / 8
            let offset = 4 * c.bytesPerRow + 4 * pixelBytes
            pixels.append((0..<pixelBytes).map { Int(bytes[offset + $0]) })
            withExtendedLifetime(c) {}
        }
        r.record(key, pixels)
    }
}
