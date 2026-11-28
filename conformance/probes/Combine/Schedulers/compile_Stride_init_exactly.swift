// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(exactly:) of the stride is failable and generic over BinaryInteger.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_init_exactly(_ r: Recorder) {
    let small: (Int8) -> ImmediateScheduler.SchedulerTimeType.Stride? = ImmediateScheduler.SchedulerTimeType.Stride.init(exactly:)
    let large: (UInt64) -> ImmediateScheduler.SchedulerTimeType.Stride? = ImmediateScheduler.SchedulerTimeType.Stride.init(exactly:)
    _ = (small, large)
    r.record("compiles", true)
}
