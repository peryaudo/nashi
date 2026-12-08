// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_locale_japanese_calendar(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let utc = TimeZone(identifier: "UTC") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = utc
    // 30 April and 1 May 2019, either side of an era change of the Japanese calendar.
    let locale = Locale(identifier: "ja_JP@calendar=japanese")
    let instants: [Double] = [578275200, 578361600]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description(with: locale) })
}
