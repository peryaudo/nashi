// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_implicit_omitted_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    r.record("omitted", f.string(from: DateComponents(day: 2, hour: 3)))
    r.record("zero", f.string(from: DateComponents(day: 2, hour: 3, minute: 0, second: 0)))
}
