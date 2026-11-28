// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge7.merge(with:) takes a publisher of the output and failure of the merge and returns Publishers.Merge8 of the publishers of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge7_merge_with_1(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge7<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, Z: Publisher>(_ merged: Publishers.Merge7<A, B, C, D, E, F, G>, _ z: Z) -> Publishers.Merge8<A, B, C, D, E, F, G, Z> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output, G.Failure == Z.Failure, G.Output == Z.Output { merged.merge(with: z) }
    r.record("compiles", true)
}
