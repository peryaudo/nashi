// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prepend(_:) with a sequence returns Publishers.Concatenate of a sequence publisher of that sequence and the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prepend_sequence(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Concatenate<Publishers.Sequence<ClosedRange<Int>, Oops>, PassthroughSubject<Int, Oops>> = upstream.prepend(1...2)
        _ = publisher
    }
    func generic<P: Publisher, S: Sequence>(_ upstream: P, _ elements: S) -> Publishers.Concatenate<Publishers.Sequence<S, P.Failure>, P> where S.Element == P.Output { upstream.prepend(elements) }
    r.record("compiles", true)
}
