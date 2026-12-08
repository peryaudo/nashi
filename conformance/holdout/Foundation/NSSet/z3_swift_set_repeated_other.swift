// SPDX-License-Identifier: Apache-2.0
// Z3: over 100 fresh Swift Sets of three NSNull(), how many do not have a count of 1.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z3_swift_set_repeated_other(_ r: Recorder) {
    var wrong = 0
    var equalHashes = 0
    for _ in 0..<100 {
        let a = NSNull(), b = NSNull(), c = NSNull()
        let s: Set<NSNull> = [a, b, c]
        if s.count != 1 { wrong += 1 }
        if a.hash == c.hash && a.hashValue == b.hashValue { equalHashes += 1 }
    }
    r.record("sets_not_one", wrong)
    r.record("equal_hash_values", equalHashes)
}
