// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.append(_:) with a publisher of the same output and failure returns Publishers.Concatenate of the receiver and that publisher.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_append_publisher(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<PassthroughSubject<Int, Oops>, Empty<Int, Oops>> = upstream.append(Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ upstream: P, _ publisher: Q) -> Publishers.Concatenate<P, Q> where Q.Failure == P.Failure, Q.Output == P.Output { upstream.append(publisher) }
    r.record("compiles", true)
}
