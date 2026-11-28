// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge4.merge(with:_:_:_:) takes four publishers of the output and failure of the merge and returns Publishers.Merge8 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge4_merge_with_4(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge4<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, Z: Publisher, Y: Publisher, X: Publisher, W: Publisher>(_ merged: Publishers.Merge4<A, B, C, D>, _ z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge8<A, B, C, D, Z, Y, X, W> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output { merged.merge(with: z, y, x, w) }
    r.record("compiles", true)
}
