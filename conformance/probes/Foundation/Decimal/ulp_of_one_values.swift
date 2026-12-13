// SPDX-License-Identifier: Apache-2.0
// ulp of 1, 1.5 and 100 (U6).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_ulp_of_one_values(_ r: Recorder) {
    r.record("one", Decimal(1).ulp.description)
    r.record("one_point_five", dec("1.5").ulp.description)
    r.record("hundred", Decimal(100).ulp.description)
}
