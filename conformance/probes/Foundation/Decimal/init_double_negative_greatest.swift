// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of the negated greatest finite Double, the finite neighbor of minus infinity (U3).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_double_negative_greatest(_ r: Recorder) {
    let v: Double = -Double.greatestFiniteMagnitude
    let x = Decimal(v)
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
