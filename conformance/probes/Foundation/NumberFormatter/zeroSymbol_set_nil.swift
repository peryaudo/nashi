// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_zeroSymbol_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.zeroSymbol = "-"
    f.zeroSymbol = nil
    r.record("readBack", f.zeroSymbol)
    r.record("string", f.string(from: 0))
}
