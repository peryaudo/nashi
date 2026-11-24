// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveInfinitySymbol_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveInfinitySymbol = "pos infinity"
    r.record("readBack", f.positiveInfinitySymbol)
    r.record("string", f.string(from: NSNumber(value: Double.infinity)))
}
