// SPDX-License-Identifier: Apache-2.0
// A Set and a Dictionary key over equal values (U8).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_hash_set_of_equal_values(_ r: Recorder) {
    r.record("count", Set([Decimal(1), dec("1.00"), dec("10") / 10]).count)
    var d: [Decimal: String] = [:]
    d[dec("2.50")] = "first"
    d[dec("2.5")] = "second"
    r.record("entries", d.count)
    r.record("value", d[dec("2.500")])
}
