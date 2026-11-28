// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Collect.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Collect_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Collect<Just<Int>>, Publishers.Collect<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
