// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_empty_string_error_details(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    var object: AnyObject?
    var range = NSRange(location: 0, length: 0)
    var outcome = "returned"
    var domain: String? = nil
    var code: Int? = nil
    do {
        try f.getObjectValue(&object, for: "", range: &range)
    } catch {
        outcome = "threw"
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("outcome", outcome)
    r.record("domain", domain)
    r.record("code", code)
    r.record("objectIsNil", object == nil)
}
