// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropUntilOutput.==(_:_:) has the documented type where the two publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_DropUntilOutput_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.DropUntilOutput<Just<Int>, Just<String>>, Publishers.DropUntilOutput<Just<Int>, Just<String>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
