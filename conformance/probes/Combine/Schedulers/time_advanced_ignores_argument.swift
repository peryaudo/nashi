// SPDX-License-Identifier: Apache-2.0
// Documented: now advanced by different strides compared with each other.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_advanced_ignores_argument(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let a = now.advanced(by: .seconds(1))
    let b = now.advanced(by: .milliseconds(1))
    let c = now.advanced(by: Stride(-3))
    r.record("a == b", a == b)
    r.record("a == c", a == c)
    r.record("b < a", b < a)
}
