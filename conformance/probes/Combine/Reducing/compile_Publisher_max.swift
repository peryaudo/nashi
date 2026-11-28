// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.max() exists where the output is Comparable and returns Publishers.Comparison over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_max(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Comparison<PassthroughSubject<Int, Oops>> = upstream.max()
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P) -> Publishers.Comparison<P> where P.Output: Comparable { upstream.max() }
    r.record("compiles", true)
}
