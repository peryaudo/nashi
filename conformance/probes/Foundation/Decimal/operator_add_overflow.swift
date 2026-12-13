// SPDX-License-Identifier: Apache-2.0
// The greatest magnitude added to itself (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_add_overflow(_ r: Recorder) {
    let x = Decimal.greatestFiniteMagnitude + Decimal.greatestFiniteMagnitude
    r.record("isNaN", x.isNaN)
    r.record("description", x.description)
}
