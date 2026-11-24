// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeInfinity_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNegativeInfinity = ["color": "red"]
    f.textAttributesForNegativeInfinity = [:]
    r.record("emptyIsNil", f.textAttributesForNegativeInfinity == nil)
    r.record("emptyCount", f.textAttributesForNegativeInfinity?.count)
    f.textAttributesForNegativeInfinity = ["color": "red"]
    f.textAttributesForNegativeInfinity = nil
    r.record("nilIsNil", f.textAttributesForNegativeInfinity == nil)
}
