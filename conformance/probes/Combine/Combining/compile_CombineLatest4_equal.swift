// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest4.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest4_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.CombineLatest4<Just<Int>, Just<String>, Just<Int>, Just<String>>, Publishers.CombineLatest4<Just<Int>, Just<String>, Just<Int>, Just<String>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
