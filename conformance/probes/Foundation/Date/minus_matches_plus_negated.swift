// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_matches_plus_negated(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("sameAsPlusNegated", date - 0.1 == date + -0.1)
    r.record("isDifference", (date - 0.1).timeIntervalSinceReferenceDate == 0.3 - 0.1)
}
