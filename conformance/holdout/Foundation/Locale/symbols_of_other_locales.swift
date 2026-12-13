// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_symbols_of_other_locales(_ r: Recorder) {
    func sc(_ s: String?) -> [UInt32]? { s?.unicodeScalars.map { $0.value } }
let ids: [String] = ["en_AU", "es_MX", "it_IT", "ko_KR", "nl_BE", "sv_SE", "de_CH", "fr_CH", "pl_PL"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, [sc(l.decimalSeparator), sc(l.groupingSeparator), sc(l.currencySymbol), sc(l.quotationBeginDelimiter), sc(l.quotationEndDelimiter), sc(l.alternateQuotationBeginDelimiter), sc(l.alternateQuotationEndDelimiter)])
    }
}
