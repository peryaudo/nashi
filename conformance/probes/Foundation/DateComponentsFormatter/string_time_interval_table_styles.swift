// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_string_time_interval_table_styles(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.allowedUnits = [.hour, .minute, .second]
    f.unitsStyle = .positional
    r.record("positional", f.string(from: TimeInterval(34890)))
    f.unitsStyle = .abbreviated
    r.record("abbreviated", f.string(from: TimeInterval(34890)))
    f.unitsStyle = .short
    r.record("short", f.string(from: TimeInterval(34890)))
    f.unitsStyle = .full
    r.record("full", f.string(from: TimeInterval(34890)))
    f.unitsStyle = .spellOut
    r.record("spellOut", f.string(from: TimeInterval(34890)))
    f.unitsStyle = .brief
    r.record("brief", f.string(from: TimeInterval(34890)))
}
