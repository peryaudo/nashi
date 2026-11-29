// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MeasureInterval is a structure generic over a publisher and a scheduler.
import Combine
import ProbeKit

func probe_Combine_Timing_compile_type_MeasureInterval(_ r: Recorder) {
    let publisher: Publishers.MeasureInterval<Just<Int>, ImmediateScheduler> = Publishers.MeasureInterval(upstream: Just(1), scheduler: ImmediateScheduler.shared)
    _ = publisher
    r.record("compiles", true)
}
