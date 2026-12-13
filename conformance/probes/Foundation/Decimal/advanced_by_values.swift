// SPDX-License-Identifier: Apache-2.0
// advanced(by:) of 1.5 and 2.25 (U18).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_advanced_by_values(_ r: Recorder) {
    r.record("forward", dec("1.5").advanced(by: dec("2.25")).description)
    r.record("backward", dec("1.5").advanced(by: dec("-2.25")).description)
    r.record("zero", dec("1.5").advanced(by: 0).description)
}
