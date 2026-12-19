// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_wide_shallow_bitmap(_ r: Recorder) {
    let width = 40_000
    let c = CGContext(data: nil, width: width, height: 1, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    r.record("created", c != nil)
    guard let c else { return }
    r.record("stride", c.bytesPerRow)
    let columns = [100, 32740, 32760, 32767, 32768, 32775, 32800, 39990]
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    func pixels() -> [[Int]] {
        columns.map { column in
            (0..<4).map { Int(bytes[4 * column + $0]) }
        }
    }
    r.record("initial", pixels())
    c.setFillColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.fill(CGRect(x: 1000, y: 0, width: 38000, height: 1))
    r.record("filled", pixels())
    c.clear(CGRect(x: 32750, y: 0, width: 40, height: 1))
    r.record("cleared", pixels())
    withExtendedLifetime(c) {}
}
