// SPDX-License-Identifier: Apache-2.0
// The least nonzero magnitude squared (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_multiply_underflow(_ r: Recorder) {
    let x = Decimal.leastNonzeroMagnitude * Decimal.leastNonzeroMagnitude
    r.record("isNaN", x.isNaN)
    r.record("isZero", x.isZero)
    r.record("description", x.description)
}
