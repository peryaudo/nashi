// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_juniper_survey(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    }, releaseInfo: nil)
    let candidate = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: false, callbacks: &callbacks)
    r.record("created", candidate != nil)
    guard let pattern = candidate else { return }
    let space = CGColorSpace(patternBaseSpace: CGColorSpaceCreateDeviceRGB())!
    var components: [CGFloat] = [0.7, 0.3, 0.5, 1]
    let width = 64
    let height = 64
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let color = CGColor(patternSpace: space, pattern: pattern, components: components)!
        guard let copy = color.copy(alpha: 0.5) else { r.record("copyCreated", false); return }
        r.record("samePattern", copy.pattern === pattern)
        r.record("alpha", Double(copy.alpha))
        context.setFillColor(copy)
        context.fill(CGRect(x: -128, y: -128, width: 256, height: 256))
        let points: [(Int, Int)] = [(5, 5), (13, 5), (5, 13), (13, 13), (37, 37), (45, 37), (37, 45), (45, 45), (53, 21), (61, 21), (53, 29), (61, 29)]
        let samples = points.map { x, y in
            let offset = ((height - 1 - y) * width + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
        withExtendedLifetime(pattern) {}
    }
}
