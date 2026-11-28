// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge4.merge(with:) takes a publisher of the output and failure of the merge and returns Publishers.Merge5 of the publishers of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge4_merge_with_1(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge4<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge5<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, Z: Publisher>(_ merged: Publishers.Merge4<A, B, C, D>, _ z: Z) -> Publishers.Merge5<A, B, C, D, Z> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == Z.Failure, D.Output == Z.Output { merged.merge(with: z) }
    r.record("compiles", true)
}
