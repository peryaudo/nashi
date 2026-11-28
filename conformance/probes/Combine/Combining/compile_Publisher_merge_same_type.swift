// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.merge(with:) with a publisher of the type of the receiver returns Publishers.MergeMany of that type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_merge_same_type(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>, _ other: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.MergeMany<PassthroughSubject<Int, Oops>> = upstream.merge(with: other)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ other: P) -> Publishers.MergeMany<P> { upstream.merge(with: other) }
    r.record("compiles", true)
}
