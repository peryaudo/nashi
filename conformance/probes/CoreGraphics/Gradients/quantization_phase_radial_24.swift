// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_quantization_phase_radial_24(_ r: Recorder) {
    let width = 96
    let height = 64
    let length = 24
    let translations = [0, 1, 8, 16]
    let distances = Array(2...(length - 2))
    let rows = Array(16...47)
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 1, 1, 1, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    r.record("rows", rows)
    r.record("distances", distances)
    for translation in translations {
        let origin = 14 + translation
        let columns = distances.map { origin + $0 }
        r.record("columns_" + String(translation), columns)
        for row in rows {
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            bytes.withUnsafeMutableBytes { buffer in
                let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                        bitsPerComponent: 8, bytesPerRow: width * 4,
                                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                // Translate the geometry with the sampled bitmap row and columns.
                let y = CGFloat(height - 1 - row) + 0.5
                let center = CGPoint(x: CGFloat(origin - 8) + 0.5, y: y)
                context.drawRadialGradient(gradient, startCenter: center, startRadius: 8,
                                           endCenter: center, endRadius: CGFloat(8 + length), options: [])
                let samples = columns.map { x in
                    let index = (row * width + x) * 4
                    return (0..<4).map { Double(buffer[index + $0]) / 255 }
                }
                r.record("shift_" + String(translation) + "_row_" + String(row), samples, as: .sample)
            }
        }
    }
}
