// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_french_numbers(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fr_FR")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .spellOut
    f.allowedUnits = [.minute]
    r.record("s1260", f.string(from: TimeInterval(1260)))
    r.record("s4860", f.string(from: TimeInterval(4860)))
    r.record("s5460", f.string(from: TimeInterval(5460)))
}
