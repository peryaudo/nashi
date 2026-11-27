// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceEmpty.output has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_ReplaceEmpty_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>>) -> Int = { $0.output }
    _ = get
    r.record("compiles", true)
}
