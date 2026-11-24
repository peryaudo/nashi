// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_other_whitespace(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("tab", f.number(from: "\t5")?.doubleValue)
    r.record("newline", f.number(from: "5\n")?.doubleValue)
    r.record("emSpace", f.number(from: "\u{2003}5")?.doubleValue)
    r.record("noBreakSpace", f.number(from: "5\u{00A0}")?.doubleValue)
}
