// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prepend(_:) with elements returns Publishers.Concatenate of a sequence publisher of an array and the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prepend_elements(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<Publishers.Sequence<[Int], Oops>, PassthroughSubject<Int, Oops>> = upstream.prepend(1, 2)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ a: P.Output, _ b: P.Output) -> Publishers.Concatenate<Publishers.Sequence<[P.Output], P.Failure>, P> { upstream.prepend(a, b) }
    r.record("compiles", true)
}
