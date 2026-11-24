// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_spaces_tabs(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("leadingTwo", f.number(from: "  17")?.doubleValue)
    r.record("tab", f.number(from: "\t17")?.doubleValue)
    r.record("newline", f.number(from: "17\n")?.doubleValue)
    r.record("noBreakSpace", f.number(from: "\u{00A0}17")?.doubleValue)
}
