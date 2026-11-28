// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Concatenate.prefix has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Concatenate_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Concatenate<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.prefix }
    _ = get
    r.record("compiles", true)
}
