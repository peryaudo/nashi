// SPDX-License-Identifier: Apache-2.0
// Q5: whether two hashes are equal.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_hash_escaped_unreserved(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/%41") else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "http://example.com/A") else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("hashEqual", a.hash == b.hash)
    r.record("isEqual", a.isEqual(b))
}
