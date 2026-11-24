// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_between_components_empty_components(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = DateComponents()
    let end = DateComponents()
    let dc = cal.dateComponents([.day, .second], from: start, to: end)
    r.record("day", dc.day)
    r.record("second", dc.second)
}
