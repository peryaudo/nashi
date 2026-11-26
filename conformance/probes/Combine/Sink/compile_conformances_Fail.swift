// SPDX-License-Identifier: Apache-2.0
// Compile probe: Fail is a Publisher of its two types, also for a failure that is not equatable, and is Equatable when its failure is.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_Fail(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    struct PlainError: Error {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == PlainError {}
    publisher(Fail<Int, PlainError>.self)
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Fail<Int, Failed>.self)
    func attach<S: Subscriber>(_ fail: Fail<Int, PlainError>, _ subscriber: S) where S.Input == Int, S.Failure == PlainError {
        fail.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
