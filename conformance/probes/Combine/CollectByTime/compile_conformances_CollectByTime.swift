// SPDX-License-Identifier: Apache-2.0
// Compile probe for the documented declaration.
import Combine
import ProbeKit

func probe_Combine_CollectByTime_compile_conformances_CollectByTime(_ r: Recorder) {
    typealias P = PassthroughSubject<Int, Never>
    typealias S = ImmediateScheduler
    typealias Strategy = Publishers.TimeGroupingStrategy<S>
    typealias Tested = Publishers.CollectByTime<P, S>
    func need<T: Publisher>(_: T.Type) where T.Output == [Int], T.Failure == Never {}
    need(Tested.self)
    let output: Tested.Output.Type = [Int].self
    let failure: Tested.Failure.Type = Never.self
    func attach<D: Subscriber>(_ p: Tested, _ d: D) where D.Input == [Int], D.Failure == Never {
        p.receive(subscriber: d)
    }
    _ = attach as (Tested, AnySubscriber<[Int], Never>) -> Void
    _ = (output, failure)
    r.record("compiles", true)
}
