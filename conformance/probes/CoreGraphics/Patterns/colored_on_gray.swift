// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_colored_on_gray(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        c.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        c.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
        c.fill(CGRect(x: 8, y: 0, width: 8, height: 8))
        c.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
        c.fill(CGRect(x: 0, y: 8, width: 8, height: 8))
    }, releaseInfo: nil)
    let pattern = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: true, callbacks: &callbacks)!
    var bytes = [UInt8](repeating: 0, count: 64 * 64)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 64, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
        context.setFillColorSpace(CGColorSpace(patternBaseSpace: nil)!)
        context.setFillPattern(pattern, colorComponents: [1])
        context.fill(CGRect(x: 0, y: 0, width: 32, height: 64))
        context.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        context.fill(CGRect(x: 32, y: 0, width: 8, height: 16))
        context.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
        context.fill(CGRect(x: 40, y: 0, width: 8, height: 16))
        context.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
        context.fill(CGRect(x: 48, y: 0, width: 8, height: 16))
        let points = [(4, 4), (12, 4), (4, 12), (12, 12), (36, 4), (44, 4), (52, 4)]
        r.record("samples", points.map { x, y in [Double(buffer[(63 - y) * 64 + x]) / 255] }, as: .sample)
    }
}
