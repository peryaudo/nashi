// SPDX-License-Identifier: Apache-2.0
// nextUp and nextDown of 1 and 1.5 (U6).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_next_up_and_down(_ r: Recorder) {
    for (label, x) in [("one", Decimal(1)), ("half", dec("1.5"))] {
        r.record(label + "_up", x.nextUp.description)
        r.record(label + "_down", x.nextDown.description)
    }
}
