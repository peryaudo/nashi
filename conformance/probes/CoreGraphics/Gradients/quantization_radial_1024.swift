// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_quantization_radial_1024(_ r: Recorder) {
    let length = 1024
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0, 0, 0, 1, 1, 1, 1, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    r.record("created", candidate != nil)
    guard let gradient = candidate else { return }
    let width = length + 24
    let height = 12
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.drawRadialGradient(gradient, startCenter: CGPoint(x: 4, y: 5.5), startRadius: 8,
                                   endCenter: CGPoint(x: 4, y: 5.5), endRadius: CGFloat(8 + length), options: [])
        // The radial center is on the sampled row, so both geometries have
        // the same t at each column: (x + 0.5 - 12) / length.
        func sample(x: Int, y: Int) -> [Double] {
            let offset = ((height - 1 - y) * width + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", (14..<(10 + length)).map { sample(x: $0, y: 5) }, as: .sample)
    }
}
