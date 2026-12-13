// SPDX-License-Identifier: Apache-2.0
// M3: systemUptime differs from CLOCK_MONOTONIC_RAW by less than 0.1 s.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m3_uptime_vs_clock(_ r: Recorder) {
    var ts = timespec()
    clock_gettime(CLOCK_MONOTONIC_RAW, &ts)
    let mono = Double(ts.tv_sec) + Double(ts.tv_nsec) / 1e9
    r.record("close", abs(ProcessInfo.processInfo.systemUptime - mono) < 0.1)
}
