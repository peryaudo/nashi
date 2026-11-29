// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MakeConnectable is a Publisher whose Output and Failure are the upstream's and whose receive(subscriber:) takes a subscriber of them.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_conformances_MakeConnectable(_ r: Recorder) {
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    publisher(Publishers.MakeConnectable<Just<Int>>.self)
    let output: Publishers.MakeConnectable<Just<Int>>.Output.Type = Int.self
    let failure: Publishers.MakeConnectable<Just<Int>>.Failure.Type = Never.self
    func attach<S: Subscriber>(_ publisher: Publishers.MakeConnectable<Just<Int>>, _ subscriber: S) where S.Input == Int, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }
    _ = (output, failure)
    r.record("compiles", true)
}
