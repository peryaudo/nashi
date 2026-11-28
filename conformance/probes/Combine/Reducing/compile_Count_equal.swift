// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Count.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Count_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Count<Just<Int>>, Publishers.Count<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
