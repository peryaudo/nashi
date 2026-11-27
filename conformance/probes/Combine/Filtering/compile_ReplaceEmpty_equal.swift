// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceEmpty.==(_:_:) has the documented type where the upstream and its output are Equatable.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_ReplaceEmpty_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.ReplaceEmpty<Just<Int>>, Publishers.ReplaceEmpty<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
