// SPDX-License-Identifier: Apache-2.0
// L2: equal modes hash alike, and a Set keeps one of two equal modes.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l2_hash_and_set(_ r: Recorder) {
    let a = RunLoop.Mode("a")
    let b = RunLoop.Mode(rawValue: "a")
    r.record("equal_hashes", a.hashValue == b.hashValue)
    let set: Set<RunLoop.Mode> = [a, b, RunLoop.Mode("b"), RunLoop.Mode("c")]
    r.record("set_count", set.count)
}
