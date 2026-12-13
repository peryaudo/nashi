// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_nilSymbol_decimal_and_none(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.nilSymbol = "(nothing)"
    r.record("decimal", f.string(for: nil))
    f.numberStyle = .none
    r.record("none", f.string(for: nil))
}
