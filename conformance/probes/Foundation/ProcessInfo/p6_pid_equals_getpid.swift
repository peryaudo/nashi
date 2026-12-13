// SPDX-License-Identifier: Apache-2.0
// P6: processIdentifier equals getpid().
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p6_pid_equals_getpid(_ r: Recorder) {
    r.record("equal", ProcessInfo.processInfo.processIdentifier == getpid())
}
