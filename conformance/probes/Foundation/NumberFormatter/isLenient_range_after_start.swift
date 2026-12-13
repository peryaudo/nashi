// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_range_after_start(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.isLenient = true
    var object: AnyObject?
    var range = NSRange(location: 1, length: 8)
    var outcome = "returned"
    do { try f.getObjectValue(&object, for: "x  3. 25!", range: &range) } catch { outcome = "threw" }
    r.record("outcome", outcome)
    r.record("number", (object as? NSNumber)?.doubleValue)
    r.record("range", [range.location, range.length])
}
