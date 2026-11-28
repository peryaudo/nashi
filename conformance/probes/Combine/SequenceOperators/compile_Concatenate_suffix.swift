// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Concatenate.suffix has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Concatenate_suffix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Concatenate<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.suffix }
    _ = get
    r.record("compiles", true)
}
