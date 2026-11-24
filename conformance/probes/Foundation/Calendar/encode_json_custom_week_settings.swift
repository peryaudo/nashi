// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_encode_json_custom_week_settings(_ r: Recorder) {
    var cal = Calendar(identifier: .iso8601)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    cal.firstWeekday = 4
    cal.minimumDaysInFirstWeek = 2
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    var text: String? = nil
    do {
        text = String(decoding: try encoder.encode(cal), as: UTF8.self)
    } catch {
        text = "error"
    }
    r.record("json", text)
}
