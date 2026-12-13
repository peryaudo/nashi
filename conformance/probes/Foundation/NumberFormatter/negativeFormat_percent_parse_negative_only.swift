// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_percent_parse_negative_only(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.negativeFormat = "(#,##0%)"
    r.record("parsed", f.number(from: "(25%)")?.doubleValue)
}
