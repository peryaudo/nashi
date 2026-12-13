// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_symbols_of_locales(_ r: Recorder) {
    func sc(_ s: String?) -> [UInt32]? { s?.unicodeScalars.map { $0.value } }
let ids: [String] = ["en_US", "en_GB", "fr_FR", "de_DE", "ja_JP", "zh-Hant-HK", "ar_EG", "ar-AE", "hi_IN", "en_US_POSIX", "es_419", "pt_BR", "ru_RU", "th_TH", "he_IL", "", "root", "xx_YY"]
    for s in ids {
        let l = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [sc(l.decimalSeparator), sc(l.groupingSeparator), sc(l.currencySymbol), sc(l.quotationBeginDelimiter), sc(l.quotationEndDelimiter), sc(l.alternateQuotationBeginDelimiter), sc(l.alternateQuotationEndDelimiter)])
    }
}
