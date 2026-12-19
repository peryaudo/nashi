// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_Publisher_collect_options(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    func check(_ p: P, _ s: S) {
        let a: Tested = p.collect(.byTime(s, 50))
        let b: Tested = p.collect(.byTimeOrCount(s, 50, 3), options: nil)
        let c: Tested = p.collect(.byTime(s, .seconds(1)), options: nil)
        let d: Tested = p.collect(.byTimeOrCount(s, .milliseconds(500), 3))
        _ = (a, b, c, d)
    }
    _ = check
    r.record("compiles", true)
}
