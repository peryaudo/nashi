// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_size_rounding_1(_ r: Recorder) {
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    let t = CGAffineTransform(-f, -f, e, e, 0, 0)
    let v = CGSize(width: 1, height: e).applying(t)
    let numbers = [v.width, v.height].map { Double($0) }
    r.record("values", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
