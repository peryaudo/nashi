// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formattingContext_ordinal_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formattingContext = .beginningOfSentence
    r.record("decimal", f.string(from: 1234.5))
    f.numberStyle = .ordinal
    r.record("ordinal", f.string(from: 3))
}
