// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximum_get_object_value_error(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximum = 10
    var object: AnyObject?
    var range = NSRange(location: 0, length: 2)
    var domain: String? = nil
    var code: Int? = nil
    do {
        try f.getObjectValue(&object, for: "15", range: &range)
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("domain", domain)
    r.record("code", code)
    r.record("number", (object as? NSNumber)?.doubleValue)
}
