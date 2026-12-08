// SPDX-License-Identifier: Apache-2.0
// K5: nsurl as URL builds without ! or ?.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k5_nsurl_as_url(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n as URL
    r.record("relativeString", u.relativeString)
}
