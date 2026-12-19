// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_callback_isolation(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        c.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
        c.fill(CGRect(x: 8, y: 0, width: 8, height: 8))
        c.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
        c.fill(CGRect(x: 0, y: 8, width: 8, height: 8))
        c.translateBy(x: 8, y: 8)
        c.clip(to: CGRect(x: 0, y: 0, width: 2, height: 2))
        c.addRect(CGRect(x: 0, y: 0, width: 8, height: 8))
    }, releaseInfo: nil)
    let candidate = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: true, callbacks: &callbacks)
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
        context.setFillColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1)
        context.setStrokeColorSpace(space)
        context.setStrokePattern(pattern, colorComponents: components)
        context.setLineWidth(48)
        context.move(to: CGPoint(x: 24, y: 0))
        context.addLine(to: CGPoint(x: 24, y: 64))
        context.strokePath()
        r.record("ctmIdentity", context.ctm == .identity)
        r.record("pathEmpty", context.isPathEmpty)
        context.fill(CGRect(x: 48, y: 0, width: 16, height: 64))
        let points: [(Int, Int)] = [(4, 4), (12, 4), (4, 12), (12, 12), (20, 20), (28, 20), (20, 28), (28, 28), (36, 36), (44, 36), (36, 44), (44, 44), (52, 20), (60, 20), (52, 28), (60, 28)]
        let samples = points.map { x, y in
            let offset = ((height - 1 - y) * width + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
        withExtendedLifetime(pattern) {}
    }
}
