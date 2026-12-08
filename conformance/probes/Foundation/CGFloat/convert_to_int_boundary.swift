// SPDX-License-Identifier: Apache-2.0
// Int(exactly:) of a CGFloat accepts only integral values.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_convert_to_int_boundary(_ r: Recorder) {
    r.record("integral", Int(exactly: CGFloat(42)))
    r.record("fraction", Int(exactly: CGFloat(42.5)))
    r.record("negZero", Int(exactly: -CGFloat(0)))
    r.record("nan", Int(exactly: CGFloat.nan))
    r.record("infinity", Int(exactly: CGFloat.infinity))
    r.record("uint8Over", UInt8(exactly: CGFloat(256)))
    r.record("uint8Negative", UInt8(exactly: CGFloat(-1)))
}
