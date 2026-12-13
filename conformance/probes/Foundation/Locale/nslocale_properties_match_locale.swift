// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_properties_match_locale(_ r: Recorder) {
    for s in ["en_US", "fr_FR", "ja_JP", "zh-Hant-HK", "en_US@calendar=buddhist", "en_US@rg=gbzzzz", "", "xx_YY"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.localeIdentifier, n.languageCode, "\(n.regionCode ?? "nil")", "\(n.countryCode ?? "nil")", "\(n.scriptCode ?? "nil")", "\(n.variantCode ?? "nil")", n.languageIdentifier, n.calendarIdentifier, "\(n.usesMetricSystem)", "\(n.currencyCode ?? "nil")", "\(n.collationIdentifier ?? "nil")", n.collatorIdentifier])
    }
}
