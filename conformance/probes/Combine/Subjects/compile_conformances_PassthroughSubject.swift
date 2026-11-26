// SPDX-License-Identifier: Apache-2.0
// Compile probe: PassthroughSubject is a Publisher and a Subject of its output and failure, also for an output that is not equatable.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_conformances_PassthroughSubject(_ r: Recorder) {
    struct Plain {}
    struct Failed: Error, Equatable {
        var code: Int
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Failed {}
    publisher(PassthroughSubject<Plain, Failed>.self)
    func subject<S: Subject>(_: S.Type) where S.Output == Plain, S.Failure == Failed {}
    subject(PassthroughSubject<Plain, Failed>.self)
    r.record("compiles", true)
}
