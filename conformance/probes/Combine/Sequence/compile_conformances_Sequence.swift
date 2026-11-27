// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence is a Publisher of the elements of its sequence with its failure type, also for a sequence that is not equatable, and is Equatable when its sequence is.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_conformances_Sequence(_ r: Recorder) {
    struct Plain {}
    struct Failed: Error {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Failed {}
    publisher(Publishers.Sequence<[Plain], Failed>.self)
    let output: Publishers.Sequence<[Plain], Failed>.Output.Type = Plain.self
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.Sequence<[Int], Never>.self)
    func attach<S: Subscriber>(_ sequence: Publishers.Sequence<[Plain], Failed>, _ subscriber: S) where S.Input == Plain, S.Failure == Failed {
        sequence.receive(subscriber: subscriber)
    }
    _ = output
    r.record("compiles", true)
}
