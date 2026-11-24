// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingCharacter_multiple_characters(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 8
    f.paddingCharacter = "ab"
    r.record("readBack", f.paddingCharacter)
    r.record("string", f.string(from: 42))
}
