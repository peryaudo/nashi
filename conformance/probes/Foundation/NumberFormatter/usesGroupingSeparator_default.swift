// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    var values = [f.usesGroupingSeparator]
    for style in [NumberFormatter.Style.decimal, .currency, .percent, .scientific, .spellOut] {
        f.numberStyle = style
        values.append(f.usesGroupingSeparator)
    }
    r.record("values", values)
}
