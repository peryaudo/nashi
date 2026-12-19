// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_coverage_fractional_y_constantSpacingMinimalDistortion(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
        c.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 24, height: 5))
    }, releaseInfo: nil)
    let candidate = CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 24, height: 10.4), matrix: .identity, xStep: 24, yStep: 10.4, tiling: .constantSpacingMinimalDistortion, isColored: true, callbacks: &callbacks)
    r.record("created", candidate != nil)
    guard let pattern = candidate else { return }
    let space = CGColorSpace(patternBaseSpace: nil)!
    let components: [CGFloat] = [1]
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
        // Read coverage in increasing base-space y at the center of the column.
        let coverage = (0..<height).map { y in
            let offset = ((height - 1 - y) * width + 12) * 4
            return Double(buffer[offset + 3]) / 255
        }
        r.record("coverage", coverage, as: .sample)
        withExtendedLifetime(pattern) {}
    }
}
