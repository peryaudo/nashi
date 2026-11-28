// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MergeMany.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_MergeMany_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.MergeMany<Just<Int>>, Publishers.MergeMany<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
