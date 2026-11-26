// SPDX-License-Identifier: Apache-2.0
// Compile probe: ObservableObjectPublisher is a Publisher of Void that cannot fail.
import Combine
import ProbeKit

func probe_Combine_Published_compile_conformances_ObservableObjectPublisher(_ r: Recorder) {
    func publisher<P: Publisher>(_: P.Type) where P.Output == Void, P.Failure == Never {}
    publisher(ObservableObjectPublisher.self)
    let output: ObservableObjectPublisher.Output.Type = Void.self
    let failure: ObservableObjectPublisher.Failure.Type = Never.self
    func attach<S: Subscriber>(_ publisher: ObservableObjectPublisher, _ subscriber: S) where S.Input == Void, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }
    _ = (output, failure)

    r.record("compiles", true)
}
