// SPDX-License-Identifier: Apache-2.0
// The greatest magnitude times ten (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_multiply_overflow(_ r: Recorder) {
    let x = Decimal.greatestFiniteMagnitude * 10
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
