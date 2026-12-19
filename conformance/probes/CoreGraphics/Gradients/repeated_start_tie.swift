// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_repeated_start_tie(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1]
    let gradient = CGGradient(colorSpace: space, colorComponents: components,
                              locations: [0, 0, 1], count: 3)!
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setShouldAntialias(false)
        context.drawLinearGradient(gradient, start: CGPoint(x: 16.5, y: 32.5),
                                   end: CGPoint(x: 40.5, y: 32.5),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        let samples = [14, 16, 18].map { x in
            let offset = ((size - 1 - 32) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
