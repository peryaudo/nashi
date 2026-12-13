// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_is_iso_flags_other(_ r: Recorder) {
    for s in ["fr", "fra", "DE", "de", "Cyrl", "EUR", "eur", "QQQ"] {
        r.record("i:" + s, [Locale.LanguageCode(s).isISOLanguage, Locale.Region(s).isISORegion, Locale.Script(s).isISOScript, Locale.Currency(s).isISOCurrency])
    }
}
