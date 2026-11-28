// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(to:) of the stride takes an encoder and throws.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_encode(_ r: Recorder) {
    let function: (ImmediateScheduler.SchedulerTimeType.Stride) -> (any Encoder) throws -> Void = ImmediateScheduler.SchedulerTimeType.Stride.encode(to:)
    _ = function
    r.record("compiles", true)
}
