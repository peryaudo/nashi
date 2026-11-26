// SPDX-License-Identifier: Apache-2.0
// Compile probe: Just is a Publisher of its output that cannot fail, also for an output that is not equatable, and is Equatable when its output is.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_Just(_ r: Recorder) {
    struct Plain {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Never {}
    publisher(Just<Plain>.self)
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Just<Int>.self)
    func attach<S: Subscriber>(_ just: Just<Plain>, _ subscriber: S) where S.Input == Plain, S.Failure == Never {
        just.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
