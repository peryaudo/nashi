// SPDX-License-Identifier: Apache-2.0
// U10: other locales.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_ar_eg_posix(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in ["America/New_York", "Europe/London", "Asia/Tokyo", "Asia/Kolkata", "Australia/Lord_Howe"] {
        let zone = TimeZone(identifier: identifier)!
        for localeName in ["ar_EG", "en_US_POSIX"] {
            let locale = Locale(identifier: localeName)
            r.record("\(identifier).\(localeName)", styles.map { zone.localizedName(for: $0, locale: locale) })
        }
    }
}
