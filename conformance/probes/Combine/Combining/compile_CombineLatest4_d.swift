// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest4.d has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest4_d(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.CombineLatest4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<String, Oops> = { $0.d }
    _ = get
    r.record("compiles", true)
}
