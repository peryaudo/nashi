// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Comparison.init(upstream:areInIncreasingOrder:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Comparison_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int, Int) -> Bool) -> Publishers.Comparison<PassthroughSubject<Int, Oops>> = Publishers.Comparison<PassthroughSubject<Int, Oops>>.init(upstream:areInIncreasingOrder:)
    _ = make
    r.record("compiles", true)
}
