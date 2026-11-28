// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prefix(_:) takes an Int and returns Publishers.Output over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Output<PassthroughSubject<Int, Oops>> = upstream.prefix(3)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ maxLength: Int) -> Publishers.Output<P> { upstream.prefix(maxLength) }
    r.record("compiles", true)
}
