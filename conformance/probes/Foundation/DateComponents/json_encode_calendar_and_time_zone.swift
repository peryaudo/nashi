// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_calendar_and_time_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, timeZone: TimeZone(identifier: "GMT")!, year: 2024)
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("json", String(data: try! enc.encode(c), encoding: .utf8)!)
}
