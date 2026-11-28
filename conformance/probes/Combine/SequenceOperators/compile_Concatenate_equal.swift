// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Concatenate.==(_:_:) has the documented type where the two publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Concatenate_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Concatenate<Just<Int>, Just<Int>>, Publishers.Concatenate<Just<Int>, Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
