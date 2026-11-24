// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_assign_matches_minus(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 0.3)
    var date = original
    date -= 0.1
    r.record("sameAsMinus", date == original - 0.1)
    var other = original
    other += -0.1
    r.record("sameAsPlusAssignNegated", date == other)
}
