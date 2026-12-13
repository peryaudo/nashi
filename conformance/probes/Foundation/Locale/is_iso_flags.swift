// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_is_iso_flags(_ r: Recorder) {
    for s in ["en", "eng", "EN", "zz", "001", "US", "us", "Latn", "latn", "Zzzz", "USD", "usd", "XXX", ""] {
        r.record("i:" + s, [Locale.LanguageCode(s).isISOLanguage, Locale.Region(s).isISORegion, Locale.Script(s).isISOScript, Locale.Currency(s).isISOCurrency])
    }
}
