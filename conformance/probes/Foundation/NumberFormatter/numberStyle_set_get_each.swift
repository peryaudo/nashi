// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_set_get_each(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let styles: [NumberFormatter.Style] = [.none, .decimal, .percent, .scientific, .spellOut, .ordinal, .currency, .currencyAccounting, .currencyISOCode, .currencyPlural]
    var read: [Bool] = []
    for style in styles {
        f.numberStyle = style
        read.append(f.numberStyle == style)
    }
    r.record("readsBack", read)
}
