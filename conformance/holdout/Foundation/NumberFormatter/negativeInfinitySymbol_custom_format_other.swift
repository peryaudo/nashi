// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeInfinitySymbol_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeInfinitySymbol = "neg infinity"
    r.record("readBack", f.negativeInfinitySymbol)
    r.record("string", f.string(from: NSNumber(value: -Double.infinity)))
}
