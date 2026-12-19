// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_implicit_space_mixed_curve(_ r: Recorder) {
    let source = CGColorSpaceCreateDeviceRGB()
    let gray = CGColorSpaceCreateDeviceGray()
    let colors = [CGColor(colorSpace: gray, components: [0.2, 1])!,
                  CGColor(colorSpace: source, components: [0.9, 0.3, 0.65, 1])!]
    let candidate = CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: nil)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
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
