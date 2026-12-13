// SPDX-License-Identifier: Apache-2.0
// == and < with NaN (U9).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_equality_and_order_nan(_ r: Recorder) {
    let nan = Decimal.nan
    r.record("nan_equal_nan", nan == Decimal.nan)
    r.record("nan_less_one", nan < 1)
    r.record("one_less_nan", 1 < nan)
    r.record("nan_equal_one", nan == 1)
    r.record("minus_less_nan", Decimal.leastFiniteMagnitude < nan)
}
