// SPDX-License-Identifier: Apache-2.0
// Other quotients that do not terminate.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_operator_divide_sevenths(_ r: Recorder) {
    r.record("a", (Decimal(1) / Decimal(7)).description)
    r.record("b", (Decimal(50) / Decimal(6)).description)
    r.record("c", (Decimal(-1) / Decimal(9)).description)
}
