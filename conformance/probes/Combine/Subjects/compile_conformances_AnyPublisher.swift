// SPDX-License-Identifier: Apache-2.0
// Compile probe: AnyPublisher is a Publisher of its output and failure, also for an output that is not equatable, and is CustomStringConvertible and CustomPlaygroundDisplayConvertible.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_conformances_AnyPublisher(_ r: Recorder) {
    struct Plain {}
    struct Failed: Error, Equatable {
        var code: Int
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Failed {}
    publisher(AnyPublisher<Plain, Failed>.self)
    func text<T: CustomStringConvertible>(_: T.Type) {}
    text(AnyPublisher<Plain, Failed>.self)
    func playground<T: CustomPlaygroundDisplayConvertible>(_: T.Type) {}
    playground(AnyPublisher<Plain, Failed>.self)
    r.record("compiles", true)
}
