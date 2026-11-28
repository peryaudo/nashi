// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge6.d has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge6_d(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge6<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.d }
    _ = get
    r.record("compiles", true)
}
