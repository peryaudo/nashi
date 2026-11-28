// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prepend(_:) with a publisher of the same output and failure returns Publishers.Concatenate of that publisher and the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prepend_publisher(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<Empty<Int, Oops>, PassthroughSubject<Int, Oops>> = upstream.prepend(Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ upstream: P, _ publisher: Q) -> Publishers.Concatenate<Q, P> where Q.Failure == P.Failure, Q.Output == P.Output { upstream.prepend(publisher) }
    r.record("compiles", true)
}
