// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_scaled_infinite_second_row(_ r: Recorder) {
    let t = CGAffineTransform(2, 3, CGFloat.infinity, 5, 7, -11)
    let result = t.scaledBy(x: 2, y: 3)
    let numbers = [result.a, result.b, result.c, result.d, result.tx, result.ty].map { Double($0) }
    r.record("components", numbers)
}
