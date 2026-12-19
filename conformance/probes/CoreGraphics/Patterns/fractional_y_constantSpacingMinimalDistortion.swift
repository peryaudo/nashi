// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_fractional_y_constantSpacingMinimalDistortion(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        c.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 24, height: 5))
    }, releaseInfo: nil)
    let candidate = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 24, height: 10.4), matrix: .identity, xStep: 24, yStep: 10.4, tiling: .constantSpacingMinimalDistortion, isColored: true, callbacks: &callbacks)
    r.record("created", candidate != nil)
    guard let pattern = candidate else { return }
    let space = CGColorSpace(patternBaseSpace: nil)!
    var components: [CGFloat] = [1]
    let width = 24
    let height = 240
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColorSpace(space)
        context.setFillPattern(pattern, colorComponents: components)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let points: [(Int, Int)] = (0...20).flatMap { n -> [(Int, Int)] in
            let a = 10 * n + 2
            let b = 10 * n + 7
            return [(12, a), (12, b)]
        } + [(12, 102), (12, 107)]
        let samples = points.map { x, y in
            let offset = ((height - 1 - y) * width + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
        withExtendedLifetime(pattern) {}
    }
}
