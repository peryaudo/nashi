// SPDX-License-Identifier: Apache-2.0
// B6: the base of AnyHashable(NSURL).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b6_base_type(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let h = AnyHashable(n)
    r.record("baseIsURL", h.base is URL)
    r.record("baseIsNSURL", h.base is NSURL)
}
