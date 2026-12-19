// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_TimeGroupingStrategy_byTimeOrCount(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    let make: (S, S.SchedulerTimeType.Stride, Int) -> Strategy = Strategy.byTimeOrCount
    _ = make
    r.record("compiles", true)
}
