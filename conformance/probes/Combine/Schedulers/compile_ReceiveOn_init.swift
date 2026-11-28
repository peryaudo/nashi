// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:scheduler:options:) of Publishers.ReceiveOn takes the three without a default.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ReceiveOn_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler, ImmediateScheduler.SchedulerOptions?) -> Publishers.ReceiveOn<Just<Int>, ImmediateScheduler> = Publishers.ReceiveOn.init(upstream:scheduler:options:)
    _ = function
    r.record("compiles", true)
}
