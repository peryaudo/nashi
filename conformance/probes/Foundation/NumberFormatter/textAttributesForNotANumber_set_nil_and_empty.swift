// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNotANumber_set_nil_and_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNotANumber = ["color": "red"]
    f.textAttributesForNotANumber = [:]
    r.record("emptyIsNil", f.textAttributesForNotANumber == nil)
    r.record("emptyCount", f.textAttributesForNotANumber?.count)
    f.textAttributesForNotANumber = ["color": "red"]
    f.textAttributesForNotANumber = nil
    r.record("nilIsNil", f.textAttributesForNotANumber == nil)
}
