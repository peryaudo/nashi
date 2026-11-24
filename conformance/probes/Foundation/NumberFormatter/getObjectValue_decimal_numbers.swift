// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_decimal_numbers(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    var object: AnyObject?
    var range = NSRange(location: 0, length: 3)
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "0.1", range: &range)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("isDecimalNumber", object is NSDecimalNumber)
    r.record("text", (object as? NSNumber)?.stringValue)
}
