// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest4.b has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest4_b(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.CombineLatest4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<String, Oops> = { $0.b }
    _ = get
    r.record("compiles", true)
}
