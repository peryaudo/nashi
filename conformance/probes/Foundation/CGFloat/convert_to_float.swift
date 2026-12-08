// SPDX-License-Identifier: Apache-2.0
// Float(cg) rounds to the nearest Float; overflow gives infinity.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_convert_to_float(_ r: Recorder) {
    r.record("tenthBits", Float(CGFloat(0.1)).bitPattern)
    r.record("halfBits", Float(CGFloat(0.5)).bitPattern)
    r.record("hugeIsInfinite", Float(CGFloat(1e300)).isInfinite)
    r.record("tinyBits", Float(CGFloat(1e-300)).bitPattern)
    r.record("nan", Float(CGFloat.nan).isNaN)
    r.record("negInfinity", Float(-CGFloat.infinity) == -Float.infinity)
}
