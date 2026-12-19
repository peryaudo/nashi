// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_reuse_across_contexts(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
    func makeGradient() -> CGGradient {
        CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)!
    }
    func paint(_ gradient: CGGradient, radial: Bool) -> [[Double]] {
        let size = 64
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        return bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            if radial {
                context.drawRadialGradient(gradient, startCenter: CGPoint(x: 32, y: 32), startRadius: 8,
                                           endCenter: CGPoint(x: 32, y: 32), endRadius: 24, options: [])
            } else {
                context.drawLinearGradient(gradient, start: CGPoint(x: 16, y: 32),
                                           end: CGPoint(x: 48, y: 32), options: [])
            }
            return [(32, 32), (43, 32), (44, 32), (52, 32), (5, 32)].map { x, y in
                let offset = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
        }
    }
    let reused = makeGradient()
    let first = paint(reused, radial: false)
    let second = paint(reused, radial: true)
    r.record("linear", first, as: .sample)
    r.record("radial", second, as: .sample)
    r.record("sameLinear", first == paint(makeGradient(), radial: false))
    r.record("sameRadial", second == paint(makeGradient(), radial: true))
}
