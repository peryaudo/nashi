// SPDX-License-Identifier: Apache-2.0
// C1 with other reads: RunLoop.current read three times is one object; a Set of the three holds one.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_c1_current_identity_other(_ r: Recorder) {
    let loops = [RunLoop.current, RunLoop.current, RunLoop.current]
    r.record("identical", loops[0] === loops[1] && loops[1] === loops[2])
    r.record("equal", loops[0] == loops[2])
    r.record("set_count", Set(loops).count)
}
