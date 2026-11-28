// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(upstream:scheduler:options:) of Publishers.SubscribeOn takes the three without a default.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SubscribeOn_init(_ r: Recorder) {
    let function: (Just<Int>, ImmediateScheduler, ImmediateScheduler.SchedulerOptions?) -> Publishers.SubscribeOn<Just<Int>, ImmediateScheduler> = Publishers.SubscribeOn.init(upstream:scheduler:options:)
    _ = function
    r.record("compiles", true)
}
