// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForPositiveInfinity_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForPositiveInfinity = ["color": "red"]
    f.textAttributesForPositiveInfinity = [:]
    r.record("emptyIsNil", f.textAttributesForPositiveInfinity == nil)
    r.record("emptyCount", f.textAttributesForPositiveInfinity?.count)
    f.textAttributesForPositiveInfinity = ["color": "red"]
    f.textAttributesForPositiveInfinity = nil
    r.record("nilIsNil", f.textAttributesForPositiveInfinity == nil)
}
