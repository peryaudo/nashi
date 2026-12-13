// SPDX-License-Identifier: Apache-2.0
// nextUp and nextDown of zero and a negative value.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_next_up_negative_and_zero(_ r: Recorder) {
    r.record("zero_up", Decimal(0).nextUp.description)
    r.record("zero_down", Decimal(0).nextDown.description)
    r.record("negative_up", dec("-2.5").nextUp.description)
    r.record("negative_down", dec("-2.5").nextDown.description)
}
