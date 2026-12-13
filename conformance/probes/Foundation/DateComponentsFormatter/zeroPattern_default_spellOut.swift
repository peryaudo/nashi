// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroPattern_default_spellOut(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .spellOut
    f.allowedUnits = [.hour, .minute, .second]
    f.zeroFormattingBehavior = .`default`
    r.record("p000", f.string(from: DateComponents(hour: 0, minute: 0, second: 0)))
    r.record("p001", f.string(from: DateComponents(hour: 0, minute: 0, second: 3)))
    r.record("p010", f.string(from: DateComponents(hour: 0, minute: 2, second: 0)))
    r.record("p011", f.string(from: DateComponents(hour: 0, minute: 2, second: 3)))
    r.record("p100", f.string(from: DateComponents(hour: 1, minute: 0, second: 0)))
    r.record("p101", f.string(from: DateComponents(hour: 1, minute: 0, second: 3)))
    r.record("p110", f.string(from: DateComponents(hour: 1, minute: 2, second: 0)))
    r.record("p111", f.string(from: DateComponents(hour: 1, minute: 2, second: 3)))
}
