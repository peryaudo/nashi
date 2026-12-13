// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of minus zero (U3).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_double_negative_zero(_ r: Recorder) {
    let v: Double = -0.0
    let x = Decimal(v)
    r.record("description", x.description)
    r.record("isSignMinus", x.isSignMinus)
    r.record("isZero", x.isZero)
}
