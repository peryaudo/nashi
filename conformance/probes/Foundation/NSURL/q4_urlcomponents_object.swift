// SPDX-License-Identifier: Apache-2.0
// Q4: isEqual(_:) with an NSURLComponents of the same text, which is not an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q4_urlcomponents_object(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a"),
          let c = URLComponents(string: "http://example.com/a") else {
        r.record("unwrapped", false)
        return
    }
    let other: Any? = c as NSURLComponents
    r.record("isEqual", a.isEqual(other))
    r.record("components_url_equal", c.url == (a as URL))
}
