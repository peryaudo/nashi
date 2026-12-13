// SPDX-License-Identifier: Apache-2.0
// quietNaN as an operand and a sort element.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_constants_quietnan_in_arithmetic(_ r: Recorder) {
    r.record("sum", (Decimal.quietNaN + 5).isNaN)
    r.record("less", Decimal.quietNaN < 5)
    r.record("class", String(describing: Decimal.quietNaN.floatingPointClass))
}
