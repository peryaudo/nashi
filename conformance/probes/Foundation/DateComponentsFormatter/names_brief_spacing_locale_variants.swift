// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_spacing_locale_variants(_ r: Recorder) {
    let locales = [
        "ar_EG", "ar_EG@numbers=latn", "ar_SA", "ar_SA@numbers=arab",
        "ar_MA", "ar_MA@numbers=arab", "fa_IR", "fa_IR@numbers=latn",
        "hi_IN", "hi_IN@numbers=deva", "kn_IN", "kn_IN@numbers=knda",
        "en_US", "en_GB", "en_IN", "en_IN@numbers=deva",
        "fr_FR", "fr_CA", "it_IT", "it_CH", "pt_BR", "pt_PT",
    ]
    let samples: [(String, NSCalendar.Unit, DateComponents)] = [
        ("oneMonth", .month, DateComponents(month: 1)),
        ("twoWeeks", .weekOfMonth, DateComponents(weekOfMonth: 2)),
        ("threeDays", .day, DateComponents(day: 3)),
        ("oneHour", .hour, DateComponents(hour: 1)),
        ("twoMinutes", .minute, DateComponents(minute: 2)),
        ("elevenSeconds", .second, DateComponents(second: 11)),
        ("hourMinuteSecond", [.hour, .minute, .second],
         DateComponents(hour: 1, minute: 2, second: 11)),
    ]

    for locale in locales {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: locale)
        calendar.timeZone = TimeZone(identifier: "GMT")!
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar

        for (styleName, style) in [("brief", DateComponentsFormatter.UnitsStyle.brief), ("short", .short)] {
            formatter.unitsStyle = style
            for (sampleName, units, components) in samples {
                formatter.allowedUnits = units
                r.record(locale + "_" + styleName + "_" + sampleName, formatter.string(from: components))
            }
        }
    }
}
