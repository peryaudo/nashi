// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSeparator_parse_original_rejected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSeparator = "_"
    r.record("custom", f.number(from: "1_234")?.doubleValue)
    r.record("original", f.number(from: "1,234")?.doubleValue)
}
