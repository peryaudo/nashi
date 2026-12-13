// SPDX-License-Identifier: Apache-2.0
// P7: a variable set before a read shows in environment.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p7_env_set_before_first_read(_ r: Recorder) {
    setenv("NASHI_PROBE_PI_BEFORE", "one", 1)
    r.record("value", ProcessInfo.processInfo.environment["NASHI_PROBE_PI_BEFORE"])
    unsetenv("NASHI_PROBE_PI_BEFORE")
}
