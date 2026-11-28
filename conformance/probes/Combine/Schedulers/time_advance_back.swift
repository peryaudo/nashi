// SPDX-License-Identifier: Apache-2.0
// Documented: now advanced by 10 seconds and back by -10 seconds compared with now (memo item T4).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_advance_back(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    r.record("there and back equals now", now.advanced(by: .seconds(10)).advanced(by: .seconds(-10)) == now)
}
