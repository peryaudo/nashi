// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_path_fill_after(_ r: Recorder) {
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
        context.addRect(CGRect(x: 20, y: 20, width: 12, height: 24))
        context.setFillColor(red: 0.2, green: 0.9, blue: 0.4, alpha: 1)
        context.drawLinearGradient(gradient, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), options: [])
        context.fillPath()
        let points = [(4, 32), (12, 32), (19, 32), (27, 32), (39, 32), (39, 12), (50, 32), (60, 32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
