// SPDX-License-Identifier: Apache-2.0
// Documented: now.distance(to: now).magnitude (memo item T1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_distance_same(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    r.record("magnitude", now.distance(to: now).magnitude)
    r.record("equals zero", now.distance(to: now) == Stride.zero)
}
