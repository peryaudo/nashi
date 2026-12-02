// SPDX-License-Identifier: Apache-2.0
// B5: the state one step short of perform(inModes: []) on the current loop (the call itself ends
// the process, "Ended the process" of the memo): the receiver and the modes it would be given.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_b5_inModes_empty_short(_ r: Recorder) {
    let loop = RunLoop.current
    let modes: [RunLoop.Mode] = []
    r.record("receiver_is_main", loop === RunLoop.main)
    r.record("modes_count", modes.count)
}
