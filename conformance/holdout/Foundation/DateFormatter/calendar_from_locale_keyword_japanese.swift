// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_from_locale_keyword_japanese(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ja_JP@calendar=japanese")
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.dateFormat = "y"
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("isJapanese", f.calendar?.identifier == .japanese)
    r.record("year", f.string(from: date))
}
