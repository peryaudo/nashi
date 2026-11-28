// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge5.merge(with:_:_:) takes three publishers of the output and failure of the merge and returns Publishers.Merge8 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge5_merge_with_3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge5<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, Z: Publisher, Y: Publisher, X: Publisher>(_ merged: Publishers.Merge5<A, B, C, D, E>, _ z: Z, _ y: Y, _ x: X) -> Publishers.Merge8<A, B, C, D, E, Z, Y, X> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == Z.Failure, E.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output { merged.merge(with: z, y, x) }
    r.record("compiles", true)
}
