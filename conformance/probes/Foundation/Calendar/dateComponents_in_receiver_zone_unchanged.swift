// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_in_receiver_zone_unchanged(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771710400)  // 2025-06-15T20:00:00Z
    let dc = cal.dateComponents(in: TimeZone(identifier: "Asia/Tokyo")!, from: date)
    r.record("day", dc.day)
    r.record("receiverZone", cal.timeZone.identifier)
}
