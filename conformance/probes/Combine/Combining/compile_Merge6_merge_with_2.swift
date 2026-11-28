// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge6.merge(with:_:) takes two publishers of the output and failure of the merge and returns Publishers.Merge8 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge6_merge_with_2(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge6<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, Z: Publisher, Y: Publisher>(_ merged: Publishers.Merge6<A, B, C, D, E, F>, _ z: Z, _ y: Y) -> Publishers.Merge8<A, B, C, D, E, F, Z, Y> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == Z.Failure, F.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output { merged.merge(with: z, y) }
    r.record("compiles", true)
}
