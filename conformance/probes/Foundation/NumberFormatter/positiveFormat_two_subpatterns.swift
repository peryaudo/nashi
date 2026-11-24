// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_two_subpatterns(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.positiveFormat = "#,##0.00;(#,##0.00)"
    r.record("positiveFormat", f.positiveFormat)
    r.record("negativeFormat", f.negativeFormat)
    r.record("string", f.string(from: -1234.5))
}
