// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_negative_range_component(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    for (i, loc, len) in [(0, -1, 2), (1, 0, -1), (2, -1, -1)] {
        var object: AnyObject?
        var range = NSRange(location: loc, length: len)
        var outcome = "returned"
        var code = 0
        do { try f.getObjectValue(&object, for: "123", range: &range) } catch { outcome = "threw"; code = (error as NSError).code }
        r.record("outcome\(i)", outcome)
        r.record("code\(i)", code)
        r.record("number\(i)", (object as? NSNumber)?.doubleValue)
    }
}
