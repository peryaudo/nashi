// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_duplicate_middle_colors(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let values: [CGFloat] = [1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1]
    let colors = (0..<4).map { index in
        CGColor(colorSpace: space, components: Array(values[(index * 4)..<(index * 4 + 4)]))!
    }
    let candidate = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.5, 0.5, 1])
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        let points = [(4, 32), (12, 32), (19, 32), (27, 32), (39, 32), (39, 12), (50, 32), (60, 32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
