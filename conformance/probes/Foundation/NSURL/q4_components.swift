// SPDX-License-Identifier: Apache-2.0
// Q4: isEqual(_:) with an NSDate argument, which is not an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q4_components(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let other: Any? = NSDate(timeIntervalSince1970: 0)
    r.record("isEqual", a.isEqual(other))
}
