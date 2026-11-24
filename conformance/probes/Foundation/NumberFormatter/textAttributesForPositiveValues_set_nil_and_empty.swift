// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForPositiveValues_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForPositiveValues = ["color": "red"]
    f.textAttributesForPositiveValues = [:]
    r.record("emptyIsNil", f.textAttributesForPositiveValues == nil)
    r.record("emptyCount", f.textAttributesForPositiveValues?.count)
    f.textAttributesForPositiveValues = ["color": "red"]
    f.textAttributesForPositiveValues = nil
    r.record("nilIsNil", f.textAttributesForPositiveValues == nil)
}
