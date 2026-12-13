// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_code_properties_of_locales(_ r: Recorder) {
    let ids: [String] = ["en_US", "en_GB", "fr_FR", "de_DE", "ja_JP", "zh-Hant-HK", "ar_EG", "ar-AE", "hi_IN", "en_US_POSIX", "es_419", "pt_BR", "ru_RU", "th_TH", "he_IL", "", "root", "xx_YY"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.languageCode ?? "nil")", "\(l.regionCode ?? "nil")", "\(l.scriptCode ?? "nil")", "\(l.variantCode ?? "nil")", "\(l.collationIdentifier ?? "nil")", "\(l.collatorIdentifier ?? "nil")", "\(l.currencyCode ?? "nil")", "\(l.calendar.identifier)", "\(l.usesMetricSystem)", "\(l.timeZone?.identifier ?? "nil")"])
    }
}
