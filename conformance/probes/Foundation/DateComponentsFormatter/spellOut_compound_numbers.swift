// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_compound_numbers(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .spellOut
    f.allowedUnits = [.second]
    r.record("s0", f.string(from: TimeInterval(0)))
    r.record("s21", f.string(from: TimeInterval(21)))
    r.record("s45", f.string(from: TimeInterval(45)))
    r.record("s101", f.string(from: TimeInterval(101)))
    r.record("s1000", f.string(from: TimeInterval(1000)))
    r.record("s1001", f.string(from: TimeInterval(1001)))
    r.record("s1000000", f.string(from: TimeInterval(1000000)))
}
