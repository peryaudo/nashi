// SPDX-License-Identifier: Apache-2.0
// B7: Set<URL> bridged to NSSet contains an equal NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_set_contains(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let set = Set([u]) as NSSet
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("contains", set.contains(n))
}
