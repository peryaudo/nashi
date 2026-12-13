// SPDX-License-Identifier: Apache-2.0
// A3: ending the same activity token twice.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a3_end_twice(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let t = p.beginActivity(options: .background, reason: "probe")
    p.endActivity(t)
    r.record("first", true)
    p.endActivity(t)
    r.record("second", true)
}
