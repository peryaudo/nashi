// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "(#,##0.###)"
    r.record("parenthesized", f.number(from: "(1,234.5)")?.doubleValue)
    r.record("minus", f.number(from: "-1,234.5")?.doubleValue)
}
