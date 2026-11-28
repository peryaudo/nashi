// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Drop.==(_:_:) has the documented type where the upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Drop_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Drop<Just<Int>>, Publishers.Drop<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
