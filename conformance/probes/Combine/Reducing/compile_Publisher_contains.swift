// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.contains(_:) exists where the output is Equatable, takes an element, and returns Publishers.Contains over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Contains<PassthroughSubject<Int, Oops>> = upstream.contains(3)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ output: P.Output) -> Publishers.Contains<P> where P.Output: Equatable { upstream.contains(output) }
    r.record("compiles", true)
}
