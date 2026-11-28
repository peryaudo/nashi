// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MergeMany.merge(with:) takes a publisher of the type merged and returns Publishers.MergeMany of that type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_MergeMany_merge_with(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let merge: (Publishers.MergeMany<PassthroughSubject<Int, Oops>>) -> (PassthroughSubject<Int, Oops>) -> Publishers.MergeMany<PassthroughSubject<Int, Oops>> = { merged in { merged.merge(with: $0) } }
    _ = merge
    func generic<P: Publisher>(_ merged: Publishers.MergeMany<P>, _ other: P) -> Publishers.MergeMany<P> { merged.merge(with: other) }
    r.record("compiles", true)
}
