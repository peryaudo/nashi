// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge5.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge5_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Merge5<Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>>, Publishers.Merge5<Just<Int>, Just<Int>, Just<Int>, Just<Int>, Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
