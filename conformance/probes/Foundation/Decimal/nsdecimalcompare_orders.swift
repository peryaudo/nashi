// SPDX-License-Identifier: Apache-2.0
// NSDecimalCompare of greater, smaller and equal values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_nsdecimalcompare_orders(_ r: Recorder) {
    var one = Decimal(1)
    var two = Decimal(2)
    var oneLong = dec("1.000")
    r.record("less", NSDecimalCompare(&one, &two).rawValue)
    r.record("greater", NSDecimalCompare(&two, &one).rawValue)
    r.record("same", NSDecimalCompare(&one, &oneLong).rawValue)
}
