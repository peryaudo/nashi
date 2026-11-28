// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge.merge(with:_:_:) takes three publishers of the output and failure of the merge and returns Publishers.Merge5 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge_merge_with_3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge5<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, Z: Publisher, Y: Publisher, X: Publisher>(_ merged: Publishers.Merge<A, B>, _ z: Z, _ y: Y, _ x: X) -> Publishers.Merge5<A, B, Z, Y, X> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output { merged.merge(with: z, y, x) }
    r.record("compiles", true)
}
