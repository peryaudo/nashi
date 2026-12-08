// SPDX-License-Identifier: Apache-2.0
// B5: a dynamic cast between URL and NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b5_anyobject_to_url(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let object: AnyObject = n
    let u = object as? URL
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
