// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

// The offset above a cell boundary at which concentric radial ramps draw the upper cell.
func probe_CoreGraphics_Gradients_quantization_boundary_radial_concentric(_ r: Recorder) {
    // (ramp length, cell count the two-stop ramps suggest, boundaries, pixel column)
    let cases: [(length: Int, cellCount: Int, boundaries: [Int], column: Int)] = [
        (64, 78, [1, 10, 23, 39, 61, 68, 77], 48),
        (128, 142, [1, 15, 35, 68, 71, 107, 141], 80),
    ]
    let deltas: [CGFloat] = [-0.01] + (0...40).map { CGFloat($0) * 0.00025 }
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1]
    r.record("cellOffsets", deltas.map { Double($0) })
    var painted = true
    for item in cases {
        let width = item.column + 2
        let height = 4
        let y = 1
        for boundary in item.boundaries {
            // The cell below the boundary has its midpoint on the last black stop,
            // the cell above it on the first white stop.
            let lower = (CGFloat(boundary) - 0.5) / CGFloat(item.cellCount)
            let upper = (CGFloat(boundary) + 0.5) / CGFloat(item.cellCount)
            let candidate = CGGradient(colorSpace: space, colorComponents: components,
                                       locations: [0, lower, upper, 1], count: 4)
            let key = "length_\(item.length)_column_\(item.column)_boundary_\(boundary)"
            r.record("created_" + key, candidate != nil)
            guard let gradient = candidate else { continue }
            let samples = deltas.map { delta -> Double in
                let distance = CGFloat(item.length) * (CGFloat(boundary) + delta) / CGFloat(item.cellCount)
                let point = CGPoint(x: CGFloat(item.column) + 0.5, y: CGFloat(y) + 0.5)
                var bytes = [UInt8](repeating: 0, count: width * height * 4)
                return bytes.withUnsafeMutableBytes { buffer in
                    let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                            bitsPerComponent: 8, bytesPerRow: width * 4,
                                            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    let center = CGPoint(x: point.x - (8 + distance), y: point.y)
                    context.drawRadialGradient(gradient, startCenter: center, startRadius: 8,
                                               endCenter: center, endRadius: CGFloat(8 + item.length), options: [])
                    let index = ((height - 1 - y) * width + item.column) * 4
                    painted = painted && buffer[index + 3] == 255
                    return Double(buffer[index]) / 255
                }
            }
            r.record(key, samples, as: .sample)
        }
    }
    r.record("painted", painted)
}
