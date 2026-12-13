// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompare across signs and far exponents.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalcompare_signs_and_exponents(_ r: Recorder) {
    var a = dec("-5")
    var b = dec("3")
    var c = dec("1e100")
    var d = dec("99999999999999999999999999999999999999")
    r.record("negative_positive", NSDecimalCompare(&a, &b).rawValue)
    r.record("large", NSDecimalCompare(&c, &d).rawValue)
    var z = Decimal(0)
    r.record("negative_zero", NSDecimalCompare(&a, &z).rawValue)
}
