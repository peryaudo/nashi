// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_small_filled_ellipse_block(_ r: Recorder) {
    let c = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.translateBy(x: 0, y: 16)
    c.scaleBy(x: 1, y: -1)
    c.translateBy(x: 2, y: 2)
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    c.fillEllipse(in: CGRect(x: 0, y: 0, width: 7, height: 7))
    // The alpha of the 8 by 8 pixels from (2, 2), row by row.
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    r.record("alpha", (2..<10).flatMap { y in (2..<10).map { x in Double(bytes[y * c.bytesPerRow + x * 4 + 3]) / 255 } }, as: .sample)
    withExtendedLifetime(c) {}
}
