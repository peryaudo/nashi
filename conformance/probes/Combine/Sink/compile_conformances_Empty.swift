// SPDX-License-Identifier: Apache-2.0
// Compile probe: Empty is a Publisher of its two types and is Equatable without a condition on them.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_Empty(_ r: Recorder) {
    struct Plain {}
    struct PlainError: Error {}
    func need<P: Publisher & Equatable>(_: P.Type) where P.Output == Plain, P.Failure == PlainError {}
    need(Empty<Plain, PlainError>.self)
    func attach<S: Subscriber>(_ empty: Empty<Plain, PlainError>, _ subscriber: S) where S.Input == Plain, S.Failure == PlainError {
        empty.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
