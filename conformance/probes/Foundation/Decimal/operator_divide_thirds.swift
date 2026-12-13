// SPDX-License-Identifier: Apache-2.0
// 1/3 and 2/3 with the division operator (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_divide_thirds(_ r: Recorder) {
    r.record("third", (Decimal(1) / Decimal(3)).description)
    r.record("two_thirds", (Decimal(2) / Decimal(3)).description)
    r.record("minus_two_thirds", (Decimal(-2) / Decimal(3)).description)
}
