// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge.b has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge_b(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.b }
    _ = get
    r.record("compiles", true)
}
