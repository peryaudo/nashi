// SPDX-License-Identifier: Apache-2.0
// Documented: the distance between now and now advanced by 10 seconds, both ways (memo item T1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_distance_advanced(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let later = now.advanced(by: .seconds(10))
    r.record("now to later", now.distance(to: later).magnitude)
    r.record("later to now", later.distance(to: now).magnitude)
    r.record("later to later", later.distance(to: later).magnitude)
}
