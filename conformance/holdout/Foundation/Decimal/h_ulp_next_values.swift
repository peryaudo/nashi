// SPDX-License-Identifier: Apache-2.0
// ulp, nextUp and nextDown of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_ulp_next_values(_ r: Recorder) {
    for (label, x) in [("a", dec("0.004")), ("b", dec("-70")), ("c", dec("12.25"))] {
        r.record(label + "_ulp", x.ulp.description)
        r.record(label + "_up", x.nextUp.description)
        r.record(label + "_down", x.nextDown.description)
        r.record(label + "_magnitude", x.magnitude.description)
    }
}
