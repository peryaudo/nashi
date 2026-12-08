// SPDX-License-Identifier: Apache-2.0
// K5: url as AnyObject builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k5_url_as_anyobject(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let o = u as AnyObject
    r.record("isNSURL", o is NSURL)
}
