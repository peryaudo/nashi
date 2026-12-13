// SPDX-License-Identifier: Apache-2.0
// M4: two reads separated by 0.1 s differ by at least 0.1 s and at most 1 s.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m4_uptime_after_sleep(_ r: Recorder) {
    let a = ProcessInfo.processInfo.systemUptime
    usleep(100_000)
    let d = ProcessInfo.processInfo.systemUptime - a
    r.record("at_least_0_1", d >= 0.099)
    r.record("at_most_1", d <= 1)
}
