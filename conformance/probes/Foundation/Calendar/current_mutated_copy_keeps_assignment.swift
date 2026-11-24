// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_current_mutated_copy_keeps_assignment(_ r: Recorder) {
    var copy = Calendar.current
    copy.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    copy.locale = Locale(identifier: "fr_FR")
    r.record("zone", copy.timeZone.identifier)
    r.record("locale", copy.locale?.identifier)
}
