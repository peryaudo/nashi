// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CollectByCount.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_CollectByCount_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.CollectByCount<Just<Int>>, Publishers.CollectByCount<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
