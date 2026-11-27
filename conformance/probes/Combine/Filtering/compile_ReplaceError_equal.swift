// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceError.==(_:_:) has the documented type where the upstream and its output are Equatable.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_ReplaceError_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.ReplaceError<Just<Int>>, Publishers.ReplaceError<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
