// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_spaces(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("leading", f.number(from: " 5")?.doubleValue)
    r.record("trailing", f.number(from: "5 ")?.doubleValue)
    r.record("both", f.number(from: "  5  ")?.doubleValue)
    r.record("inner", f.number(from: "5 5")?.doubleValue)
}
