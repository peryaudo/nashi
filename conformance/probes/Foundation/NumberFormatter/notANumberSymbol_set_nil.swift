// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_notANumberSymbol_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.notANumberSymbol = "not-a-number"
    f.notANumberSymbol = nil
    r.record("readBack", f.notANumberSymbol)
    r.record("string", f.string(from: NSNumber(value: Double.nan)))
}
