// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_leaves_positive_format_brackets(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let before = f.positiveFormat
    f.negativeFormat = "[#,##0.0]"
    r.record("positiveUnchanged", f.positiveFormat == before)
    r.record("positive", f.string(from: 77.25))
    r.record("negative", f.string(from: -77.25))
}
