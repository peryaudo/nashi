// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_ms_over_hour(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.minute, .second]
    r.record("s3725", f.string(from: TimeInterval(3725)))
    r.record("s605", f.string(from: TimeInterval(605)))
    r.record("s65", f.string(from: TimeInterval(65)))
    r.record("s5", f.string(from: TimeInterval(5)))
}
