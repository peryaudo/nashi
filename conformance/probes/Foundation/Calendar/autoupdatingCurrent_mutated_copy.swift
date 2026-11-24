// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_autoupdatingCurrent_mutated_copy(_ r: Recorder) {
    let original = Calendar.autoupdatingCurrent
    var copy = original
    copy.firstWeekday = original.firstWeekday % 7 + 1
    r.record("assignmentKept", copy.firstWeekday != original.firstWeekday)
    r.record("equalToAutoupdating", copy == Calendar.autoupdatingCurrent)
}
