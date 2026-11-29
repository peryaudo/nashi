// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Throttle is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_type_Throttle(_ r: Recorder) {
    let publisher: Publishers.Throttle<Just<Int>, ImmediateScheduler> = Publishers.Throttle(upstream: Just(1), interval: 1, scheduler: ImmediateScheduler.shared, latest: true)
    _ = publisher
    r.record("compiles", true)
}
