// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.IgnoreOutput.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_IgnoreOutput_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.IgnoreOutput<Just<Int>>, Publishers.IgnoreOutput<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
