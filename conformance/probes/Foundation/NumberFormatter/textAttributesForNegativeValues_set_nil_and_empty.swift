// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeValues_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNegativeValues = ["color": "red"]
    f.textAttributesForNegativeValues = [:]
    r.record("emptyIsNil", f.textAttributesForNegativeValues == nil)
    r.record("emptyCount", f.textAttributesForNegativeValues?.count)
    f.textAttributesForNegativeValues = ["color": "red"]
    f.textAttributesForNegativeValues = nil
    r.record("nilIsNil", f.textAttributesForNegativeValues == nil)
}
