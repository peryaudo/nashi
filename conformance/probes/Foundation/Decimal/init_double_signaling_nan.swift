// SPDX-License-Identifier: Apache-2.0
// init(_: Double) of a signaling NaN, another non-finite input beside infinity (U3).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_double_signaling_nan(_ r: Recorder) {
    let v = Double.signalingNaN
    let x = Decimal(v)
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
