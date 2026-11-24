// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForZero_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForZero = ["color": "red"]
    f.textAttributesForZero = [:]
    r.record("emptyIsNil", f.textAttributesForZero == nil)
    r.record("emptyCount", f.textAttributesForZero?.count)
    f.textAttributesForZero = ["color": "red"]
    f.textAttributesForZero = nil
    r.record("nilIsNil", f.textAttributesForZero == nil)
}
