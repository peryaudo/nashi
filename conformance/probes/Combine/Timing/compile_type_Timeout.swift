// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Timeout is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_type_Timeout(_ r: Recorder) {
    let publisher: Publishers.Timeout<Just<Int>, ImmediateScheduler> = Publishers.Timeout(upstream: Just(1), interval: 1, scheduler: ImmediateScheduler.shared, options: nil, customError: nil)
    _ = publisher
    r.record("compiles", true)
}
