// SPDX-License-Identifier: Apache-2.0
// == and < of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_equality_order(_ r: Recorder) {
    r.record("equal", dec("-3.0") == -3)
    r.record("less", dec("-0.1") < dec("-0.09999999999999999999"))
    r.record("sorted", [dec("5e2"), dec("499"), dec("-5"), Decimal.nan, dec("0.5")].sorted().map { $0.description })
    r.record("nan_less_nan", Decimal.nan < Decimal.nan)
    r.record("nan_equal_self", Decimal.quietNaN == Decimal.quietNaN)
}
