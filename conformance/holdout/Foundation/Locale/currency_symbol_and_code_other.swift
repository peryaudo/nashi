// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_currency_symbol_and_code_other(_ r: Recorder) {
    for s in ["en_AU", "es_MX", "ko_KR", "ru_RU", "pt_BR", "en_US@cu=jpy"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.currencyCode ?? "nil")", "\(l.currencySymbol ?? "nil")", "\(l.currency?.identifier ?? "nil")"])
    }
}
