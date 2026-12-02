// SPDX-License-Identifier: Apache-2.0
// L2 with other strings: equal modes hash alike, and a Set keeps one of each group of equal modes.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l2_hash_and_set_other(_ r: Recorder) {
    let a = RunLoop.Mode(RunLoop.Mode.default.rawValue)
    r.record("equal_hashes", a.hashValue == RunLoop.Mode.default.hashValue)
    let set: Set<RunLoop.Mode> = [a, .default, RunLoop.Mode("q"), RunLoop.Mode(rawValue: "q"), RunLoop.Mode("r")]
    r.record("set_count", set.count)
}
