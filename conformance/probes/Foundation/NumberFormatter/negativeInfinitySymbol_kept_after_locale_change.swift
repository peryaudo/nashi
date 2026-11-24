// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeInfinitySymbol_kept_after_locale_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeInfinitySymbol = "-inf"
    f.locale = Locale(identifier: "de_DE")
    r.record("value", f.negativeInfinitySymbol)
}
