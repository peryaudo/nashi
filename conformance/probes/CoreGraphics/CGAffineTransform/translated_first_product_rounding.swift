// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_translated_first_product_rounding(_ r: Recorder) {
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    let t = CGAffineTransform(e, e, 0, 0, -f, -f)
    let result = t.translatedBy(x: e, y: 0)
    let numbers = [Double(result.tx), Double(result.ty)]
    r.record("translation", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
