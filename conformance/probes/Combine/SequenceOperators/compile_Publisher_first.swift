// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.first() returns Publishers.First over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_first(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.First<PassthroughSubject<Int, Oops>> = upstream.first()
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P) -> Publishers.First<P> { upstream.first() }
    r.record("compiles", true)
}
