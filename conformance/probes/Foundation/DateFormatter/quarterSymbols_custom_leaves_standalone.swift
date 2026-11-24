// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_quarterSymbols_custom_leaves_standalone(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let standalone = f.standaloneQuarterSymbols
    f.quarterSymbols = ["Qr1", "Qr2", "Qr3", "Qr4"]
    f.dateFormat = "QQQQ|qqqq"
    let date = Date(timeIntervalSinceReferenceDate: 305566245)  // 2010-09-07T15:30:45Z
    r.record("standaloneUnchanged", f.standaloneQuarterSymbols == standalone)
    r.record("string", f.string(from: date))
}
