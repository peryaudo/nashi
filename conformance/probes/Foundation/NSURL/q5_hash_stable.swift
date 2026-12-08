// SPDX-License-Identifier: Apache-2.0
// Q5: two readings of hash.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_hash_stable(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a?b#c") else {
        r.record("unwrapped_a", false)
        return
    }
    let first = a.hash
    let second = a.hash
    r.record("stable", first == second)
}
