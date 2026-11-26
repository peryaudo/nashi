// SPDX-License-Identifier: Apache-2.0
// Compile probe: Published.Publisher is a Publisher of the value type that cannot fail.
import Combine
import ProbeKit

func probe_Combine_Published_compile_conformances_Published_Publisher(_ r: Recorder) {
    struct Plain {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Never {}
    publisher(Published<Plain>.Publisher.self)
    let output: Published<Int>.Publisher.Output.Type = Int.self
    let failure: Published<Int>.Publisher.Failure.Type = Never.self
    func attach<S: Subscriber>(_ published: Published<Plain>.Publisher, _ subscriber: S) where S.Input == Plain, S.Failure == Never {
        published.receive(subscriber: subscriber)
    }
    _ = (output, failure)

    r.record("compiles", true)
}
