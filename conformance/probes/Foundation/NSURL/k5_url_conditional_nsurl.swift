// SPDX-License-Identifier: Apache-2.0
// K5: url as? NSURL builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k5_url_conditional_nsurl(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as? NSURL
    r.record("isNil", n == nil)
}
