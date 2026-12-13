// SPDX-License-Identifier: Apache-2.0
// Holdout: the agent identity via a stored reference.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_shared_identity(_ r: Recorder) {
    let a = ProcessInfo.processInfo
    let b = ProcessInfo.processInfo
    r.record("same", a === b)
}
