// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_CollectByTime_options(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    let key: KeyPath<Tested, S.SchedulerOptions?> = \Tested.options
    _ = key
    r.record("compiles", true)
}
