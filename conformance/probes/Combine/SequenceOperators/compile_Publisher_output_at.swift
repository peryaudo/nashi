// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.output(at:) takes an Int and returns Publishers.Output over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_output_at(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Output<PassthroughSubject<Int, Oops>> = upstream.output(at: 3)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ index: Int) -> Publishers.Output<P> { upstream.output(at: index) }
    r.record("compiles", true)
}
