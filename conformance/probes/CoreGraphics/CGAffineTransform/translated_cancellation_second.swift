// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_translated_cancellation_second(_ r: Recorder) {
    let t = CGAffineTransform(1, -1, 1, 2, -1e16, -2e16)
    let result = t.translatedBy(x: 1, y: 1e16)
    let numbers = [result.a, result.b, result.c, result.d, result.tx, result.ty].map { Double($0) }
    r.record("components", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
