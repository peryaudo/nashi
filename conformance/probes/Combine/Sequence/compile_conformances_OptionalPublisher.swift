// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher is a Publisher of the wrapped type that cannot fail, also for a wrapped type that is not equatable, and is Equatable when the wrapped type is.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_conformances_OptionalPublisher(_ r: Recorder) {
    struct Plain {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Never {}
    publisher(Optional<Plain>.Publisher.self)
    let output: Optional<Plain>.Publisher.Output.Type = Plain.self
    let failure: Optional<Plain>.Publisher.Failure.Type = Never.self
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Optional<Int>.Publisher.self)
    let equal: (Optional<Int>.Publisher, Optional<Int>.Publisher) -> Bool = (==)
    func attach<S: Subscriber>(_ optional: Optional<Plain>.Publisher, _ subscriber: S) where S.Input == Plain, S.Failure == Never {
        optional.receive(subscriber: subscriber)
    }
    _ = (output, failure, equal)
    r.record("compiles", true)
}
