// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_currency_symbol_and_code(_ r: Recorder) {
    for s in ["en_US", "en_GB", "fr_FR", "ja_JP", "zh-Hant-HK", "en_US@cu=cad", "de_CH", "hi_IN", "en_US_POSIX", "", "xx_YY", "en-GB@rg=US"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.currencyCode ?? "nil")", "\(l.currencySymbol ?? "nil")", "\(l.currency?.identifier ?? "nil")"])
    }
}
