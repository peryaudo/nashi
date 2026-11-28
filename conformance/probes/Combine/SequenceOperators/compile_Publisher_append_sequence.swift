// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.append(_:) with a sequence returns Publishers.Concatenate of the receiver and a sequence publisher of that sequence.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_append_sequence(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<PassthroughSubject<Int, Oops>, Publishers.Sequence<ClosedRange<Int>, Oops>> = upstream.append(1...2)
        _ = publisher
    }
    func generic<P: Publisher, S: Sequence>(_ upstream: P, _ elements: S) -> Publishers.Concatenate<P, Publishers.Sequence<S, P.Failure>> where S.Element == P.Output { upstream.append(elements) }
    r.record("compiles", true)
}
