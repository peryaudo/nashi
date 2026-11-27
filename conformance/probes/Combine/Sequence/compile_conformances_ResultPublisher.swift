// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher is a Publisher of the success type with the failure type of its result, also where neither is equatable, and is Equatable when both are.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_conformances_ResultPublisher(_ r: Recorder) {
    struct Plain {}
    struct Failed: Error {}
    struct Same: Error, Equatable {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Failed {}
    publisher(Result<Plain, Failed>.Publisher.self)
    let output: Result<Plain, Failed>.Publisher.Output.Type = Plain.self
    let failure: Result<Plain, Failed>.Publisher.Failure.Type = Failed.self
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Result<Int, Same>.Publisher.self)
    let equal: (Result<Int, Same>.Publisher, Result<Int, Same>.Publisher) -> Bool = (==)
    func attach<S: Subscriber>(_ result: Result<Plain, Failed>.Publisher, _ subscriber: S) where S.Input == Plain, S.Failure == Failed {
        result.receive(subscriber: subscriber)
    }
    _ = (output, failure, equal)
    r.record("compiles", true)
}
