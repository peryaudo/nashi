// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType:Comparable, ImmediateScheduler.SchedulerTimeType:Strideable, ImmediateScheduler.SchedulerTimeType: values of the time type sorted, and min and max of them, compared with now.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_sorted(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let values = [now.advanced(by: .seconds(5)), now, now.advanced(by: .seconds(-5))]
    let sorted = values.sorted()
    r.record("sorted equal to now", sorted.map { $0 == now })
    r.record("min equals now", values.min() == now)
    r.record("max equals now", values.max() == now)
}
