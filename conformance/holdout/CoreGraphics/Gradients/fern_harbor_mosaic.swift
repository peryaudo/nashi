// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_fern_harbor_mosaic(_ r: Recorder) {
    let size = 72
    let length = 32
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 1, 1, 1, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let columns = Array(19..<(16 + length))
    let rows = Array(21..<37)
    r.record("columns", columns)
    r.record("rows", rows)
    for y in rows {
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let center = CGPoint(x: 9.5, y: CGFloat(y) + 0.5)
            context.drawRadialGradient(gradient, startCenter: center, startRadius: 8,
                                       endCenter: center, endRadius: CGFloat(8 + length), options: [])
            let samples = columns.map { x in
                let index = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[index + $0]) / 255 }
            }
            r.record("row_" + String(y), samples, as: .sample)
        }
    }
}
