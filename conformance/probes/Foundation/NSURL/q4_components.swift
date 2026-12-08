// SPDX-License-Identifier: Apache-2.0
// Q4: isEqual(_:) with an argument that is not an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q4_components(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let other: Any? = NSURLComponents(string: "http://example.com/a")!
    r.record("isEqual", a.isEqual(other))
}
