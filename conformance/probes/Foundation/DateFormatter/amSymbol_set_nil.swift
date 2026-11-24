// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_amSymbol_set_nil(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let original = f.amSymbol
    f.amSymbol = "ante"
    f.amSymbol = nil
    r.record("isNil", f.amSymbol == nil)
    r.record("backToOriginal", f.amSymbol == original)
    r.record("isCustom", f.amSymbol == "ante")
}
