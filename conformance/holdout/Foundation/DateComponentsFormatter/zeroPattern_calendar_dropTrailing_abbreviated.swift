// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroPattern_calendar_dropTrailing_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.year, .month, .day]
    f.zeroFormattingBehavior = .dropTrailing
    r.record("p000", f.string(from: DateComponents(year: 0, month: 0, day: 0)))
    r.record("p001", f.string(from: DateComponents(year: 0, month: 0, day: 6)))
    r.record("p010", f.string(from: DateComponents(year: 0, month: 4, day: 0)))
    r.record("p011", f.string(from: DateComponents(year: 0, month: 4, day: 6)))
    r.record("p100", f.string(from: DateComponents(year: 3, month: 0, day: 0)))
    r.record("p101", f.string(from: DateComponents(year: 3, month: 0, day: 6)))
    r.record("p110", f.string(from: DateComponents(year: 3, month: 4, day: 0)))
    r.record("p111", f.string(from: DateComponents(year: 3, month: 4, day: 6)))
}
