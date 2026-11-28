// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryComparison.init(upstream:areInIncreasingOrder:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryComparison_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int, Int) throws -> Bool) -> Publishers.TryComparison<PassthroughSubject<Int, Oops>> = Publishers.TryComparison<PassthroughSubject<Int, Oops>>.init(upstream:areInIncreasingOrder:)
    _ = make
    r.record("compiles", true)
}
