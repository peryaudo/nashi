// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(integerLiteral:) of the stride takes an Int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_init_integer_literal(_ r: Recorder) {
    let function: (Int) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.init(integerLiteral:)
    _ = function
    let literal: ImmediateScheduler.SchedulerTimeType.Stride = 3
    _ = literal
    r.record("compiles", true)
}
