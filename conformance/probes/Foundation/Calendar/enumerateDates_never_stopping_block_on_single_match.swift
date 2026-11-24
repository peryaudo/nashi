// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_enumerateDates_never_stopping_block_on_single_match(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date(timeIntervalSinceReferenceDate: 771685200)  // 2025-06-15T13:00:00Z
    var count = 0
    var first: Double? = nil
    cal.enumerateDates(startingAfter: date, matching: DateComponents(year: 2026, month: 1, day: 1, hour: 0, minute: 0, second: 0), matchingPolicy: .strict) { found, _, stop in
        count += 1
        if count == 1 { first = found?.timeIntervalSinceReferenceDate }
        if count >= 4 { stop = true }
    }
    r.record("count", count)
    r.record("first", first)
}
