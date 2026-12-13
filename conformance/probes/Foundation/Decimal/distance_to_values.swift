// SPDX-License-Identifier: Apache-2.0
// distance(to:) between 1.5 and 2.25 (U18).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_distance_to_values(_ r: Recorder) {
    r.record("forward", dec("1.5").distance(to: dec("2.25")).description)
    r.record("backward", dec("2.25").distance(to: dec("1.5")).description)
    r.record("same", dec("1.5").distance(to: dec("1.50")).description)
}
