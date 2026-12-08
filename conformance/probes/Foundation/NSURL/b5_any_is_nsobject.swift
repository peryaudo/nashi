// SPDX-License-Identifier: Apache-2.0
// B5: a dynamic cast between URL and NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b5_any_is_nsobject(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let any: Any = u
    r.record("isNSObject", any is NSObject)
}
