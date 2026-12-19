// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_cone_reversed(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.drawRadialGradient(gradient, startCenter: CGPoint(x: 40, y: 32), startRadius: 16, endCenter: CGPoint(x: 24, y: 32), endRadius: 8, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        let points = [(3, 32), (12, 32), (24, 32), (40, 32), (44, 32), (60, 32), (30, 60)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
