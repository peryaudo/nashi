// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_point_translation_cancellation_second(_ r: Recorder) {
    let t = CGAffineTransform(1, -1, 1e16, 2e16, -1e16, -2e16)
    let v = CGPoint(x: 1, y: 1).applying(t)
    let numbers = [Double(v.x), Double(v.y)]
    r.record("values", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
}
