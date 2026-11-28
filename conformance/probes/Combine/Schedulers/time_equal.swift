// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: == and != of now with now and with now advanced by 10 seconds (memo item T2).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_equal(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let later = now.advanced(by: .seconds(10))
    r.record("now == now", now == now)
    r.record("now == later", now == later)
    r.record("now != now", now != now)
    r.record("now != later", now != later)
}
