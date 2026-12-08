// SPDX-License-Identifier: Apache-2.0
// Q5: hashValue against hash.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_hashValue_vs_hash(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    r.record("equal", a.hashValue == a.hash)
}
