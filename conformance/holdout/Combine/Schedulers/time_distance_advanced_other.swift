// SPDX-License-Identifier: Apache-2.0
// Documented: the distance between now and now advanced by 37 seconds, both ways (memo item T1).
// The public set observes the same behavior with other inputs in time_distance_advanced.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_distance_advanced_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let later = now.advanced(by: .seconds(37))
    r.record("now to later", now.distance(to: later).magnitude)
    r.record("later to now", later.distance(to: now).magnitude)
    r.record("later to later", later.distance(to: later).magnitude)
}
