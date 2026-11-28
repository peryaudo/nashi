// SPDX-License-Identifier: Apache-2.0
// Documented: the distance between now and now advanced by Stride(-7) and by Stride.zero (memo item T1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_distance_negative(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let now = ImmediateScheduler.shared.now
    let earlier = now.advanced(by: Stride(-7))
    let same = now.advanced(by: .zero)
    r.record("now to earlier", now.distance(to: earlier).magnitude)
    r.record("earlier to now", earlier.distance(to: now).magnitude)
    r.record("now to same", now.distance(to: same).magnitude)
}
