// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_nested_cells(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        var innerCallbacks = CGPatternCallbacks(version: 0, drawPattern: { _, inner in
            inner.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
            inner.fill(CGRect(x: 0, y: 0, width: 4, height: 8))
        }, releaseInfo: nil)
        let inner = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 8, height: 8), matrix: .identity, xStep: 8, yStep: 8, tiling: .constantSpacing, isColored: true, callbacks: &innerCallbacks)!
        c.setFillColorSpace(CGColorSpace(patternBaseSpace: nil)!)
        c.setFillPattern(inner, colorComponents: [1])
        c.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
    }, releaseInfo: nil)
    let candidate = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 20, yStep: 20, tiling: .constantSpacing, isColored: true, callbacks: &callbacks)
    r.record("created", candidate != nil)
    guard let pattern = candidate else { return }
    let space = CGColorSpace(patternBaseSpace: nil)!
    var components: [CGFloat] = [1]
    let width = 64
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColorSpace(space)
        context.setFillPattern(pattern, colorComponents: components)
        context.fill(CGRect(x: -128, y: -128, width: 256, height: 256))
        let points: [(Int, Int)] = [(2, 4), (6, 4), (22, 24), (26, 24), (42, 44), (46, 44)]
        let samples = points.map { x, y in
            let offset = ((height - 1 - y) * width + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
        withExtendedLifetime(pattern) {}
    }
}
