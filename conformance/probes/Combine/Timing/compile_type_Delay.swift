// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Delay is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_type_Delay(_ r: Recorder) {
    let publisher: Publishers.Delay<Just<Int>, ImmediateScheduler> = Publishers.Delay(upstream: Just(1), interval: 1, tolerance: 1, scheduler: ImmediateScheduler.shared, options: nil)
    _ = publisher
    r.record("compiles", true)
}
