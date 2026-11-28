// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Output.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Output_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Output<Just<Int>>, Publishers.Output<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
