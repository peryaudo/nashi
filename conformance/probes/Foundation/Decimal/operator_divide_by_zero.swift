// SPDX-License-Identifier: Apache-2.0
// 1 divided by 0 with the operator, alone (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_divide_by_zero(_ r: Recorder) {
    let zero = Decimal(0)
    let x = Decimal(1) / zero
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
