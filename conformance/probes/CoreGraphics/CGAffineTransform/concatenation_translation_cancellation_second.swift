// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_concatenation_translation_cancellation_second(_ r: Recorder) {
    let a = CGAffineTransform(2, 3, 4, 5, 1, 1)
    let b = CGAffineTransform(1, -1, 1e16, 2e16, -1e16, -2e16)
    let t = a.concatenating(b)
    let numbers = [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
    r.record("components", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
