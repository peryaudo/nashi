// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_ms_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.minute, .second]
    r.record("s6000", f.string(from: TimeInterval(6000)))
    r.record("s36000", f.string(from: TimeInterval(36000)))
    r.record("s9", f.string(from: TimeInterval(9)))
}
