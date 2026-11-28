// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Output.range has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Output_range(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Output<PassthroughSubject<Int, Oops>>) -> CountableRange<Int> = { $0.range }
    _ = get
    r.record("compiles", true)
}
