// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_error_details(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var object: AnyObject?
    var range = NSRange(location: 0, length: 3)
    var domain: String? = nil
    var code: Int? = nil
    do {
        try f.getObjectValue(&object, for: "abc", range: &range)
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("domain", domain)
    r.record("code", code)
    r.record("objectIsNil", object == nil)
}
