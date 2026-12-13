// SPDX-License-Identifier: Apache-2.0
// P6: processIdentifier is positive.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p6_pid_positive(_ r: Recorder) {
    r.record("positive", ProcessInfo.processInfo.processIdentifier > 0)
}
