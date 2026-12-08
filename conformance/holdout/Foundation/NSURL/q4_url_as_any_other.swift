// SPDX-License-Identifier: Apache-2.0
// Q4: isEqual(_:) with a URL passed as Any.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q4_url_as_any_other(_ r: Recorder) {
    guard let a = NSURL(string: "https://example.org/p?q") else {
        r.record("unwrapped_a", false)
        return
    }
    let other: Any? = URL(string: "https://example.org/p?q")!
    r.record("isEqual", a.isEqual(other))
}
