// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryFilter.init(upstream:isIncluded:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryFilter_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> Bool) -> Publishers.TryFilter<PassthroughSubject<Int, Oops>> = Publishers.TryFilter<PassthroughSubject<Int, Oops>>.init(upstream:isIncluded:)
    _ = make
    r.record("compiles", true)
}
