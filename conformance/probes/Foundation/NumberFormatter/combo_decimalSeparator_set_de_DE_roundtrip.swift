// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_decimalSeparator_set_de_DE_roundtrip(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.decimalSeparator = "'"
    let text = f.string(from: 1234.75)
    r.record("string", text)
    r.record("parsed", text.flatMap { f.number(from: $0) }?.doubleValue)
}
