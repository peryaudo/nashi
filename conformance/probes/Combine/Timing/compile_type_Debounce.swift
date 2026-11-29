// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Debounce is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_type_Debounce(_ r: Recorder) {
    let publisher: Publishers.Debounce<Just<Int>, ImmediateScheduler> = Publishers.Debounce(upstream: Just(1), dueTime: 1, scheduler: ImmediateScheduler.shared, options: nil)
    _ = publisher
    r.record("compiles", true)
}
