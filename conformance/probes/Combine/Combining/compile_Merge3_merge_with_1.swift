// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge3.merge(with:) takes a publisher of the output and failure of the merge and returns Publishers.Merge4 of the publishers of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge3_merge_with_1(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge3<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge4<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, Z: Publisher>(_ merged: Publishers.Merge3<A, B, C>, _ z: Z) -> Publishers.Merge4<A, B, C, Z> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == Z.Failure, C.Output == Z.Output { merged.merge(with: z) }
    r.record("compiles", true)
}
