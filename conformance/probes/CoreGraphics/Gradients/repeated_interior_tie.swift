// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_repeated_interior_tie(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 1]
    let gradient = CGGradient(colorSpace: space, colorComponents: components,
                              locations: [0, 0.25, 0.25, 1], count: 4)!
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        // A length of 24 has 30 interpolation cells in the recorded ramps.
        // The quarter location is both a pixel center and the midpoint of cell 7.
        context.setShouldAntialias(false)
        context.drawLinearGradient(gradient, start: CGPoint(x: 16.5, y: 32.5),
                                   end: CGPoint(x: 40.5, y: 32.5), options: [])
        let samples = [20, 22, 24].map { x in
            let offset = ((size - 1 - 32) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
