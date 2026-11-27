// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.removeDuplicates() exists where the output is Equatable and returns Publishers.RemoveDuplicates over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_remove_duplicates(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>> = upstream.removeDuplicates()
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P) -> Publishers.RemoveDuplicates<P> where P.Output: Equatable { upstream.removeDuplicates() }
    r.record("compiles", true)
}
