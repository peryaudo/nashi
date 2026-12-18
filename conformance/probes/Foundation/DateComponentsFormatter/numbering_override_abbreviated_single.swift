// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_numbering_override_abbreviated_single(_ r: Recorder) {
    let locales = ["ar_SA", "ar_SA@numbers=latn", "ar_SA@numbers=arab",
                   "fr_CH", "fr_CH@numbers=arab", "fr_CH@numbers=latn"]
    for locale in locales {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: locale)
        calendar.timeZone = TimeZone(identifier: "GMT")!
        let f = DateComponentsFormatter()
        f.calendar = calendar
        f.unitsStyle = .abbreviated
        f.allowedUnits = [.second]
        r.record(locale + "_components", f.string(from: DateComponents(second: 1234)))
        r.record(locale + "_interval", f.string(from: TimeInterval(1234)))
    }
}
