// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_from_components_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .coptic)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    let dc = cal.dateComponents([.calendar], from: date)
    r.record("isCoptic", dc.calendar?.identifier == .coptic)
}
