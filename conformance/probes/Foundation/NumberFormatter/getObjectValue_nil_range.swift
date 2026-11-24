// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_nil_range(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var object: AnyObject?
    var outcome = "returned"
    do {
        try f.getObjectValue(&object, for: "1,234.5", range: nil)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
}
