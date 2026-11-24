// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForZero_string_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let before = f.string(from: 0)
    f.textAttributesForZero = ["color": "red"]
    r.record("same", f.string(from: 0) == before)
    r.record("string", f.string(from: 0))
}
