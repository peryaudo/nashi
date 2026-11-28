// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.CombineLatest<Just<Int>, Just<String>>, Publishers.CombineLatest<Just<Int>, Just<String>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
