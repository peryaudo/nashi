// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip3.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Zip3_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Zip3<Just<Int>, Just<String>, Just<Int>>, Publishers.Zip3<Just<Int>, Just<String>, Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
