// SPDX-License-Identifier: Apache-2.0
// A2: beginActivity and endActivity of one token return normally.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a2_begin_end_returns(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let t = p.beginActivity(options: .background, reason: "probe")
    p.endActivity(t)
    r.record("returned", true)
}
