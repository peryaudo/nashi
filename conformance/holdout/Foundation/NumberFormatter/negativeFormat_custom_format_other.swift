// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "#0.0 'below'"
    r.record("readBack", f.negativeFormat)
    r.record("string", f.string(from: -7.25))
}
