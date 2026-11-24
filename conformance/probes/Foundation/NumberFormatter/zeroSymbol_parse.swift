// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_zeroSymbol_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.zeroSymbol = "zero"
    r.record("symbol", f.number(from: "zero")?.doubleValue)
    r.record("digit", f.number(from: "0")?.doubleValue)
}
