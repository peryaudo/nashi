// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroPattern_hms_dropTrailing_positional(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .minute, .second]
    f.zeroFormattingBehavior = .dropTrailing
    r.record("p000", f.string(from: DateComponents(hour: 0, minute: 0, second: 0)))
    r.record("p001", f.string(from: DateComponents(hour: 0, minute: 0, second: 9)))
    r.record("p010", f.string(from: DateComponents(hour: 0, minute: 7, second: 0)))
    r.record("p011", f.string(from: DateComponents(hour: 0, minute: 7, second: 9)))
    r.record("p100", f.string(from: DateComponents(hour: 11, minute: 0, second: 0)))
    r.record("p101", f.string(from: DateComponents(hour: 11, minute: 0, second: 9)))
    r.record("p110", f.string(from: DateComponents(hour: 11, minute: 7, second: 0)))
    r.record("p111", f.string(from: DateComponents(hour: 11, minute: 7, second: 9)))
}
