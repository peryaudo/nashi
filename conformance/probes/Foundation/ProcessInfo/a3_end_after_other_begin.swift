// SPDX-License-Identifier: Apache-2.0
// A3 one step short: two live tokens, each ended once.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a3_end_after_other_begin(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let t1 = p.beginActivity(options: .background, reason: "probe one")
    let t2 = p.beginActivity(options: .userInitiated, reason: "probe two")
    p.endActivity(t1)
    p.endActivity(t2)
    r.record("returned", true)
}
