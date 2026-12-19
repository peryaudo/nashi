// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_quantization_spatial_horizontal_128(_ r: Recorder) {
    let length = 128
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 1, 1, 1, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let size = length + 32
    let centerIndex = 12
    let center = CGPoint(x: 12.5, y: 12.5)
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let axisX: CGFloat = 1
        let axisY: CGFloat = 0
        let norm = hypot(axisX, axisY)
        let start = CGPoint(x: center.x + 8 * axisX / norm, y: center.y + 8 * axisY / norm)
        let end = CGPoint(x: center.x + CGFloat(8 + length) * axisX / norm,
                          y: center.y + CGFloat(8 + length) * axisY / norm)
        context.drawLinearGradient(gradient, start: start, end: end, options: [])
        let orientations: [(String, Int, Int)] = [("horizontal", 1, 0)]
        for (orientation, axisX, axisY) in orientations {
            let norm = hypot(Double(axisX), Double(axisY))
            for offset in -3...3 {
                var positions: [[Int]] = []
                var samples: [[Double]] = []
                for distance in 0...(length + 8) {
                    let dx = distance * axisX - offset * axisY
                    let dy = distance * axisY + offset * axisX
                    let projection = Double(distance) * norm
                    let radialDistance = hypot(Double(dx), Double(dy))
                    // For both geometries, stay clear of the start and end by 1.5 pixels.
                    // At offset zero the linear and radial parameters are identical.
                    guard projection >= 9.5, radialDistance >= 9.5,
                          projection <= Double(length) + 6.5,
                          radialDistance <= Double(length) + 6.5 else { continue }
                    let x = centerIndex + dx
                    let y = centerIndex + dy
                    let index = ((size - 1 - y) * size + x) * 4
                    positions.append([x, y])
                    samples.append((0..<4).map { Double(buffer[index + $0]) / 255 })
                }
                let key = orientation + "_" + String(offset)
                r.record(key + "Positions", positions)
                r.record(key, samples, as: .sample)
            }
        }
    }
}
