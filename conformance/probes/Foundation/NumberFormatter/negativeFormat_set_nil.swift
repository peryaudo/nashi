// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "(#,##0.00)"
    f.negativeFormat = nil
    r.record("readBack", f.negativeFormat)
    r.record("string", f.string(from: -1234.5))
}
