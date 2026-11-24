// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_nilSymbol_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.nilSymbol = "none"
    r.record("number", f.number(from: "none")?.doubleValue)
    r.record("isNil", f.number(from: "none") == nil)
}
