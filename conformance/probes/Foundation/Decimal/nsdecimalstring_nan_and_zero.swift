// SPDX-License-Identifier: Apache-2.0
// NSDecimalString of NaN and zero.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalstring_nan_and_zero(_ r: Recorder) {
    var nan = Decimal.nan
    var zero = Decimal(0)
    r.record("nan", NSDecimalString(&nan, Locale(identifier: "de_DE")))
    r.record("zero", NSDecimalString(&zero, Locale(identifier: "de_DE")))
}
