// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_plus_assign_matches_plus(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 0.3)
    var date = original
    date += 0.1
    r.record("sameAsPlus", date == original + 0.1)
    var other = original
    other.addTimeInterval(0.1)
    r.record("sameAsAddTimeInterval", date == other)
}
