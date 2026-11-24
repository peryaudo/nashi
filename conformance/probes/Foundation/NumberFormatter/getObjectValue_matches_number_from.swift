// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_getObjectValue_matches_number_from(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var object: AnyObject?
    var range = NSRange(location: 0, length: 8)
    _ = try? f.getObjectValue(&object, for: "98,765.5", range: &range)
    r.record("same", (object as? NSNumber) == f.number(from: "98,765.5"))
}
