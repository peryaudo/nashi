// SPDX-License-Identifier: Apache-2.0
// P1: the agent is the same object after reading other members.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p1_shared_identity_after_other_reads(_ r: Recorder) {
    let a = ProcessInfo.processInfo
    _ = a.processName
    _ = a.arguments
    r.record("same", a === ProcessInfo.processInfo)
}
