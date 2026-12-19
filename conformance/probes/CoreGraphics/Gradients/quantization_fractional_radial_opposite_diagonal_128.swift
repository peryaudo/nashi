// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_quantization_fractional_radial_opposite_diagonal_128(_ r: Recorder) {
    let length = 128
    // The existing public ramps suggest this candidate cell count.
    // Place the pixel center at the indicated candidate boundary and vary its parameter.
    let cellCount: CGFloat = 142
    let boundary: CGFloat = 68
    let deltas: [CGFloat] = [-0.01, -0.002, -0.001, -0.0005, -0.0001, 0,
                              0.0001, 0.0005, 0.001, 0.002, 0.01]
    let axisX: CGFloat = 1
    let axisY: CGFloat = -1
    let norm = hypot(axisX, axisY)
    let ux = axisX / norm
    let uy = axisY / norm
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 1, 1, 1, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let size = length + 32
    let base = length / 2 + 16
    let positions = [(base, base), (base + 1, base), (base, base + 1), (base + 1, base + 1)]
    r.record("cellOffsets", deltas.map { Double($0) })
    r.record("positions", positions.map { x, y in [x, y] })
    for (row, delta) in deltas.enumerated() {
        let distance = CGFloat(length) * (boundary + delta) / cellCount
        let samples = positions.map { x, y in
            let point = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5)
            var bytes = [UInt8](repeating: 0, count: size * size * 4)
            return bytes.withUnsafeMutableBytes { buffer in
                let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                        bitsPerComponent: 8, bytesPerRow: size * 4,
                                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let center = CGPoint(x: point.x - (8 + distance) * ux, y: point.y - (8 + distance) * uy)
                context.drawRadialGradient(gradient, startCenter: center, startRadius: 8,
                                           endCenter: center, endRadius: CGFloat(8 + length), options: [])
                let index = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[index + $0]) / 255 }
            }
        }
        r.record("offset_" + String(row), samples, as: .sample)
    }
}
