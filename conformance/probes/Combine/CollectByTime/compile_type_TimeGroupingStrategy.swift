// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_type_TimeGroupingStrategy(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    func check(_ strategy: Strategy) {
        switch strategy {
        case .byTime(let scheduler, let stride): _ = (scheduler, stride)
        case .byTimeOrCount(let scheduler, let stride, let count): _ = (scheduler, stride, count)
        @unknown default: break
        }
    }
    _ = check
    r.record("compiles", true)
}
