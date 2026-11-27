// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.RemoveDuplicates.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_RemoveDuplicates_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int, Int) -> Bool) -> Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>> = Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
