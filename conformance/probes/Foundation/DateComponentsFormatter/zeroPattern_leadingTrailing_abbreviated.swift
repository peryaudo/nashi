// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroPattern_leadingTrailing_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.zeroFormattingBehavior = [.dropLeading, .dropTrailing]
    r.record("p0000", f.string(from: DateComponents(day: 0, hour: 0, minute: 0, second: 0)))
    r.record("p0001", f.string(from: DateComponents(day: 0, hour: 0, minute: 0, second: 5)))
    r.record("p0010", f.string(from: DateComponents(day: 0, hour: 0, minute: 4, second: 0)))
    r.record("p0011", f.string(from: DateComponents(day: 0, hour: 0, minute: 4, second: 5)))
    r.record("p0100", f.string(from: DateComponents(day: 0, hour: 3, minute: 0, second: 0)))
    r.record("p0101", f.string(from: DateComponents(day: 0, hour: 3, minute: 0, second: 5)))
    r.record("p0110", f.string(from: DateComponents(day: 0, hour: 3, minute: 4, second: 0)))
    r.record("p0111", f.string(from: DateComponents(day: 0, hour: 3, minute: 4, second: 5)))
    r.record("p1000", f.string(from: DateComponents(day: 2, hour: 0, minute: 0, second: 0)))
    r.record("p1001", f.string(from: DateComponents(day: 2, hour: 0, minute: 0, second: 5)))
    r.record("p1010", f.string(from: DateComponents(day: 2, hour: 0, minute: 4, second: 0)))
    r.record("p1011", f.string(from: DateComponents(day: 2, hour: 0, minute: 4, second: 5)))
    r.record("p1100", f.string(from: DateComponents(day: 2, hour: 3, minute: 0, second: 0)))
    r.record("p1101", f.string(from: DateComponents(day: 2, hour: 3, minute: 0, second: 5)))
    r.record("p1110", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 0)))
    r.record("p1111", f.string(from: DateComponents(day: 2, hour: 3, minute: 4, second: 5)))
}
