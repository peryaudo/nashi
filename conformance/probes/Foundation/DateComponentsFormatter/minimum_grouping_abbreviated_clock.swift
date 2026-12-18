// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_minimum_grouping_abbreviated_clock(_ r: Recorder) {
    let locales = ["es_ES", "pl_PL", "pt_PT", "it_IT", "hu_HU", "bg_BG"]
    for locale in locales {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: locale)
        calendar.timeZone = TimeZone(identifier: "GMT")!
        let f = DateComponentsFormatter()
        f.calendar = calendar
        f.unitsStyle = .abbreviated
        f.allowedUnits = [.hour, .minute, .second]
        for hours in [999, 1000, 1234, 9999, 10000, 12345] {
            let components = DateComponents(hour: hours, minute: 5, second: 6)
            r.record(locale + "_" + String(hours), f.string(from: components))
        }
    }
}
