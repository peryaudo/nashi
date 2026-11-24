// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingCharacter_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 8
    f.paddingCharacter = "0"
    r.record("readBack", f.paddingCharacter)
    r.record("string", f.string(from: -7.5))
}
