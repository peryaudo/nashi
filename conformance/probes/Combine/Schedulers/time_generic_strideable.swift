// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType:Strideable, ImmediateScheduler.SchedulerTimeType.distance(to:): the time type used through a function generic over Strideable.
import Combine
import ProbeKit

func probe_Combine_Schedulers_time_generic_strideable(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    func span<T: Strideable>(_ a: T, _ b: T) -> T.Stride {
        return a.distance(to: b)
    }
    func step<T: Strideable>(_ a: T, _ n: T.Stride) -> T {
        return a.advanced(by: n)
    }
    let now = ImmediateScheduler.shared.now
    r.record("span", span(now, step(now, .seconds(4))).magnitude)
    r.record("step equals now", step(now, .seconds(4)) == now)
}
