// SPDX-License-Identifier: Apache-2.0
// P7: a variable set after a read shows in the next read (live) or not (snapshot).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p7_env_set_after_read(_ r: Recorder) {
    _ = ProcessInfo.processInfo.environment
    setenv("NASHI_PROBE_PI_AFTER", "two", 1)
    r.record("value", ProcessInfo.processInfo.environment["NASHI_PROBE_PI_AFTER"])
    unsetenv("NASHI_PROBE_PI_AFTER")
}
