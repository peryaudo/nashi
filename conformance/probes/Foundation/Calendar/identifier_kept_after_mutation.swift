// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_kept_after_mutation(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    cal.firstWeekday = 3
    cal.minimumDaysInFirstWeek = 5
    r.record("isJapanese", cal.identifier == .japanese)
}
