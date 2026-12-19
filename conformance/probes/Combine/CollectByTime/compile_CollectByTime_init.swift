// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_CollectByTime_init(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    let make: (P, Strategy, S.SchedulerOptions?) -> Tested = Tested.init(upstream:strategy:options:)
    _ = make
    r.record("compiles", true)
}
