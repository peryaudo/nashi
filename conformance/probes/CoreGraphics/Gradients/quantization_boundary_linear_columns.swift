// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

// The same offsets for a long ramp, and at two distant pixel columns.
func probe_CoreGraphics_Gradients_quantization_boundary_linear_columns(_ r: Recorder) {
    // (ramp length, cell count the two-stop ramps suggest, boundaries, pixel column)
    let cases: [(length: Int, cellCount: Int, boundaries: [Int], column: Int)] = [
        (256, 270, [1, 23, 68, 135, 202, 269], 144),
        (24, 30, [15], 8),
        (24, 30, [15], 200),
        (48, 62, [23], 8),
        (48, 62, [23], 200),
        (64, 78, [61], 8),
        (64, 78, [61], 200),
        (128, 142, [68], 8),
        (128, 142, [68], 200),
        (256, 270, [135], 8),
        (256, 270, [135], 200),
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
                    let start = CGPoint(x: point.x - distance, y: point.y)
                    let end = CGPoint(x: start.x + CGFloat(item.length), y: start.y)
                    context.drawLinearGradient(gradient, start: start, end: end, options: [])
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
