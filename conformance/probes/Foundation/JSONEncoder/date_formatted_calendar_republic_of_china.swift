// SPDX-License-Identifier: Apache-2.0
// formatted(_:) writes the date in the calendar of the formatter: .republicOfChina.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_date_formatted_calendar_republic_of_china(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .republicOfChina)
    f.timeZone = TimeZone(secondsFromGMT: 0)
    f.dateFormat = "G y-MM-dd"
    let e = JSONEncoder()
    e.dateEncodingStrategy = .formatted(f)
    do {
        let data = try e.encode([Date(timeIntervalSince1970: 1_000_000_000)])
        r.record("json", String(data: data, encoding: .utf8))
        r.record("error", "none")
    } catch {
        r.record("json", nil as String?)
        r.record("error", "thrown")
    }
}
