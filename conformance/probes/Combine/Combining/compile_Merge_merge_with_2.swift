// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge.merge(with:_:) takes two publishers of the output and failure of the merge and returns Publishers.Merge4 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge_merge_with_2(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge4<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, Z: Publisher, Y: Publisher>(_ merged: Publishers.Merge<A, B>, _ z: Z, _ y: Y) -> Publishers.Merge4<A, B, Z, Y> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output { merged.merge(with: z, y) }
    r.record("compiles", true)
}
