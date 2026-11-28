// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.last() returns Publishers.Last over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_last(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Last<PassthroughSubject<Int, Oops>> = upstream.last()
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P) -> Publishers.Last<P> { upstream.last() }
    r.record("compiles", true)
}
