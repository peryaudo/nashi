// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(floatLiteral:) of the stride takes a Double.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_init_float_literal(_ r: Recorder) {
    let function: (Double) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.init(floatLiteral:)
    _ = function
    let literal: ImmediateScheduler.SchedulerTimeType.Stride = 1.5
    _ = literal
    r.record("compiles", true)
}
