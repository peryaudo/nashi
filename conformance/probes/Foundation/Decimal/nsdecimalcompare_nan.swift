// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompare with NaN (U9).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalcompare_nan(_ r: Recorder) {
    var nan = Decimal.nan
    var other = Decimal.nan
    var one = Decimal(1)
    r.record("nan_one", NSDecimalCompare(&nan, &one).rawValue)
    r.record("one_nan", NSDecimalCompare(&one, &nan).rawValue)
    r.record("nan_nan", NSDecimalCompare(&nan, &other).rawValue)
}
