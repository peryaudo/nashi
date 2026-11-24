// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_timeZone_copy_independent(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var copy = cal
    copy.timeZone = TimeZone(identifier: "Europe/Paris")!
    r.record("original", cal.timeZone.identifier)
    r.record("copy", copy.timeZone.identifier)
}
