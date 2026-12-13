// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of infinity, alone (U3).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_double_infinity(_ r: Recorder) {
    let v = Double.infinity
    let x = Decimal(v)
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
