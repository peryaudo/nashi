// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_encode_json_nil_locale(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    cal.locale = nil
    cal.firstWeekday = 1
    cal.minimumDaysInFirstWeek = 1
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
