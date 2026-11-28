// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.append(_:) with elements returns Publishers.Concatenate of the receiver and a sequence publisher of an array with the failure type of the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_append_elements(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<PassthroughSubject<Int, Oops>, Publishers.Sequence<[Int], Oops>> = upstream.append(1, 2)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ a: P.Output, _ b: P.Output) -> Publishers.Concatenate<P, Publishers.Sequence<[P.Output], P.Failure>> { upstream.append(a, b) }
    r.record("compiles", true)
}
