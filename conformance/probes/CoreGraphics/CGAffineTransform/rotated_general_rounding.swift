// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rotated_general_rounding(_ r: Recorder) {
    let t = CGAffineTransform(1.3, 2.7, -3.1, 5.9, 7, -11)
    let result = t.rotated(by: -0.4)
    let numbers = [result.a, result.b, result.c, result.d, result.tx, result.ty].map { Double($0) }
    r.record("components", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
