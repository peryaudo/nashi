// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Multicast is a Publisher whose Output and Failure are the upstream's and whose receive(subscriber:) takes a subscriber of them.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_conformances_Multicast(_ r: Recorder) {
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    publisher(Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.self)
    let output: Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.Output.Type = Int.self
    let failure: Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.Failure.Type = Never.self
    func attach<S: Subscriber>(_ publisher: Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>, _ subscriber: S) where S.Input == Int, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }
    _ = (output, failure)
    r.record("compiles", true)
}
