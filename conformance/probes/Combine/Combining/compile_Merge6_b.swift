// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge6.b has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge6_b(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge6<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.b }
    _ = get
    r.record("compiles", true)
}
