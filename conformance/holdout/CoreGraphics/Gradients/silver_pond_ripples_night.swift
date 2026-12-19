// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_silver_pond_ripples_night(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let values: [CGFloat] = [0.25, 0.7, 0.1, 1, 0.75, 0.2, 0.9, 1]
    let colors = (0..<2).map { index in
        CGColor(colorSpace: space, components: Array(values[(index * 4)..<(index * 4 + 4)]))!
    }
    let candidate = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 1])
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.drawRadialGradient(gradient, startCenter: CGPoint(x: 32, y: 32), startRadius: 8, endCenter: CGPoint(x: 32, y: 32), endRadius: 24, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        let points = [(32, 32), (37, 32), (43, 32), (48, 32), (52, 32), (32, 48), (58, 32), (60, 32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
