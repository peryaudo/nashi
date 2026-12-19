// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_identical_radial_boundary(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [1, 0, 0, 1, 0, 0, 1, 1]
    let gradient = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)!
    let size = 64
    let center = CGPoint(x: 32.5, y: 32.5)
    for raw in 0...3 {
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setShouldAntialias(false)
            context.drawRadialGradient(gradient, startCenter: center, startRadius: 8,
                                       endCenter: center, endRadius: 8,
                                       options: CGGradientDrawingOptions(rawValue: UInt32(raw)))
            let points = [(38, 32), (40, 32), (42, 32), (24, 32), (32, 40), (32, 24)]
            let samples = points.map { x, y in
                let offset = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
            r.record("options_" + String(raw), samples, as: .sample)
        }
    }
}
