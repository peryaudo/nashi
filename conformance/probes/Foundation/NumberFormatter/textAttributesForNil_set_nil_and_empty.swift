// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNil_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNil = ["color": "red"]
    f.textAttributesForNil = [:]
    r.record("emptyIsNil", f.textAttributesForNil == nil)
    r.record("emptyCount", f.textAttributesForNil?.count)
    f.textAttributesForNil = ["color": "red"]
    f.textAttributesForNil = nil
    r.record("nilIsNil", f.textAttributesForNil == nil)
}
