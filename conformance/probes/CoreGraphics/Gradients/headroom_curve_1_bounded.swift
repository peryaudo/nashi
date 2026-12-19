// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_headroom_curve_1_bounded(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        let components: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
        let candidate = CGGradient(headroom: 1, colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
        r.record("created", candidate != nil)
        guard let gradient = candidate else { return }
        r.record("headroom", Double(gradient.contentHeadroom))
        let size = 64
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.drawLinearGradient(gradient, start: CGPoint(x: 4, y: 32), end: CGPoint(x: 60, y: 32), options: [])
            let points = [(0, 32), (2, 32)] + (6...57).map { ($0, 32) } + [(32, 12), (62, 32)]
            let samples = points.map { x, y in
                let offset = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
            r.record("samples", samples, as: .sample)
        }
    }
}
