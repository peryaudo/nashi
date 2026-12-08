// SPDX-License-Identifier: Apache-2.0
// B6: the hash values of the two AnyHashable.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b6_hash_values(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("equal", AnyHashable(n).hashValue == AnyHashable(u).hashValue)
}
