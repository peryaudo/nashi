// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_pad_positional_implicit_omitted(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.zeroFormattingBehavior = .pad
    r.record("omitted", f.string(from: DateComponents(minute: 7)))
    r.record("zero", f.string(from: DateComponents(minute: 7, second: 0)))
}
