// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Comparison.areInIncreasingOrder has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Comparison_areInIncreasingOrder(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Comparison<PassthroughSubject<Int, Oops>>) -> ((Int, Int) -> Bool) = { $0.areInIncreasingOrder }
    _ = get
    r.record("compiles", true)
}
