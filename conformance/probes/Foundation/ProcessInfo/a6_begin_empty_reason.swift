// SPDX-License-Identifier: Apache-2.0
// beginActivity with an empty reason string.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a6_begin_empty_reason(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let t = p.beginActivity(options: .background, reason: "")
    r.record("returned", true)
    p.endActivity(t)
}
