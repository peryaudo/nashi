// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_range_out_of_bounds(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    for (i, loc, len) in [(0, 1, 2), (1, 3, 0), (2, 0, 3)] {
        var object: AnyObject?
        var range = NSRange(location: loc, length: len)
        var outcome = "returned"
        do { try f.getObjectValue(&object, for: "123", range: &range) } catch { outcome = "threw" }
        r.record("outcome\(i)", outcome)
        r.record("number\(i)", (object as? NSNumber)?.doubleValue)
        r.record("range\(i)", [range.location, range.length])
    }
}
