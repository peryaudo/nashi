// SPDX-License-Identifier: Apache-2.0
// Holdout: environment after setenv with another name and value.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_env_set_after_read(_ r: Recorder) {
    _ = ProcessInfo.processInfo.environment["PATH"]
    setenv("NASHI_PROBE_PI_H", "", 1)
    r.record("value", ProcessInfo.processInfo.environment["NASHI_PROBE_PI_H"])
    unsetenv("NASHI_PROBE_PI_H")
}
