// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_without_number_placeholders(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "'neg'"
    r.record("readBack", f.negativeFormat)
    r.record("string", f.string(from: -5))
}
