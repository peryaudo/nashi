// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of NaN (U3).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_double_nan(_ r: Recorder) {
    let v = Double.nan
    let x = Decimal(v)
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
