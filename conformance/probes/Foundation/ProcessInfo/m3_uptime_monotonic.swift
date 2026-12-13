// SPDX-License-Identifier: Apache-2.0
// M3: systemUptime is positive and two reads do not decrease.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m3_uptime_monotonic(_ r: Recorder) {
    let a = ProcessInfo.processInfo.systemUptime
    let b = ProcessInfo.processInfo.systemUptime
    r.record("positive", a > 0)
    r.record("non_decreasing", b >= a)
}
