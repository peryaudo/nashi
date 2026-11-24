// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_monthSymbols_set_fewer_than_twelve(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.monthSymbols = ["Only1", "Only2"]
    f.dateFormat = "MMMM"
    let january = Date(timeIntervalSinceReferenceDate: 285249600)  // 2010-01-15T12:00:00Z
    r.record("symbols", f.monthSymbols)
    r.record("string", f.string(from: january))
}
