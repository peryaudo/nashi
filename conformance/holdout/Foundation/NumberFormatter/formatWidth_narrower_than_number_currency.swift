// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatWidth_narrower_than_number_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.formatWidth = 4
    f.paddingCharacter = "_"
    r.record("string", f.string(from: 98765.5))
}
