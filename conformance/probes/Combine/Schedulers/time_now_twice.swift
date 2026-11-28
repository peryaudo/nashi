// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: two values of now read one after the other compared with == (memo item T4).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_now_twice(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let first = ImmediateScheduler.shared.now
    let second = ImmediateScheduler.shared.now
    r.record("equal", first == second)
    r.record("less", first < second)
}
