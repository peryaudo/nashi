// SPDX-License-Identifier: Apache-2.0
// P7: a variable that is not set is absent.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p7_env_missing(_ r: Recorder) {
    r.record("value", ProcessInfo.processInfo.environment["NASHI_PROBE_PI_NEVER_SET"])
}
