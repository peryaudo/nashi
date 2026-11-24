// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_currency_placeholder(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.positiveFormat = "\u{00A4}#,##0.00"
    r.record("single", f.string(from: 1234.5))
    f.positiveFormat = "\u{00A4}\u{00A4} #,##0.00"
    r.record("double", f.string(from: 1234.5))
}
