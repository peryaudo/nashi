// SPDX-License-Identifier: Apache-2.0
// Q5: whether two hashes are equal.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_hash_different_initializers(_ r: Recorder) {
    guard let a = NSURL(string: "file:///nashi/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let b = NSURL(fileURLWithPath: "/nashi/a", isDirectory: false)
    r.record("hashEqual", a.hash == b.hash)
    r.record("isEqual", a.isEqual(b))
}
