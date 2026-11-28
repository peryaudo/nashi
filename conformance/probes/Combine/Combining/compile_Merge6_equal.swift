// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge6.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge6_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Merge6<Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>>, Publishers.Merge6<Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
