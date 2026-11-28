// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge3.merge(with:_:) takes two publishers of the output and failure of the merge and returns Publishers.Merge5 of the publishers of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge3_merge_with_2(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ merged: Publishers.Merge3<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) {
        let publisher: Publishers.Merge5<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = merged.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<A: Publisher, B: Publisher, C: Publisher, Z: Publisher, Y: Publisher>(_ merged: Publishers.Merge3<A, B, C>, _ z: Z, _ y: Y) -> Publishers.Merge5<A, B, C, Z, Y> where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output { merged.merge(with: z, y) }
    r.record("compiles", true)
}
