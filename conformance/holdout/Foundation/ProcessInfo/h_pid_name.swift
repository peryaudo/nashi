// SPDX-License-Identifier: Apache-2.0
// Holdout: pid relations.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_pid_name(_ r: Recorder) {
    r.record("pid_matches", Int(ProcessInfo.processInfo.processIdentifier) == Int(getpid()))
}
