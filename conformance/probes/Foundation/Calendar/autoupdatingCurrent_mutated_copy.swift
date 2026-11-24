// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_autoupdatingCurrent_mutated_copy(_ r: Recorder) {
    var copy = Calendar.autoupdatingCurrent
    copy.timeZone = TimeZone(identifier: "UTC")!
    r.record("equalToAutoupdating", copy == Calendar.autoupdatingCurrent)
    r.record("zone", copy.timeZone.identifier)
}
