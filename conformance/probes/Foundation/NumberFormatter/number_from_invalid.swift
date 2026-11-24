// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_invalid(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("letters", f.number(from: "abc")?.doubleValue)
    r.record("empty", f.number(from: "")?.doubleValue)
    r.record("onlySpace", f.number(from: " ")?.doubleValue)
    r.record("trailingLetters", f.number(from: "12abc")?.doubleValue)
    r.record("leadingLetters", f.number(from: "abc12")?.doubleValue)
}
