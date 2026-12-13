// SPDX-License-Identifier: Apache-2.0
// Arithmetic on NaN (U4).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_operator_nan_operand(_ r: Recorder) {
    r.record("add", (Decimal.nan + 1).isNaN)
    r.record("subtract", (1 - Decimal.nan).isNaN)
    r.record("multiply", (Decimal.nan * 0).isNaN)
    r.record("divide", (Decimal.nan / 2).isNaN)
}
