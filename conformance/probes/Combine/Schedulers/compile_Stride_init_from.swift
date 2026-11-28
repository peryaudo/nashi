// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(from:) of the stride takes a decoder and throws.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_init_from(_ r: Recorder) {
    let function: (any Decoder) throws -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.init(from:)
    _ = function
    r.record("compiles", true)
}
