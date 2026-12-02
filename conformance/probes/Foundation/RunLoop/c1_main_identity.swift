// SPDX-License-Identifier: Apache-2.0
// C1: RunLoop.main read twice is one object, equal to itself with equal hashes.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_c1_main_identity(_ r: Recorder) {
    let first = RunLoop.main
    let second = RunLoop.main
    r.record("identical", first === second)
    r.record("equal", first == second)
    r.record("equal_hashes", first.hashValue == second.hashValue)
}
