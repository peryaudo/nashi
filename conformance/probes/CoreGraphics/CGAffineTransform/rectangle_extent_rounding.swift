// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_extent_rounding(_ r: Recorder) {
    let t = CGAffineTransform(3, 0, 0, 1, 0.7, 0)
    let rect = CGRect(x: 0.1, y: 2, width: 0.2, height: 4)
    let v = rect.applying(t)
    let numbers = [Double(v.origin.x), Double(v.size.width), Double(rect.maxX * 3 + 0.7 - (rect.minX * 3 + 0.7)), Double(rect.size.width * 3)]
    r.record("values", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
