// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryRemoveDuplicates.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryRemoveDuplicates_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int, Int) throws -> Bool) -> Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>> = Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
