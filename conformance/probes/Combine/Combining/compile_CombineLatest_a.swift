// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest.a has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest_a(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.CombineLatest<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.a }
    _ = get
    r.record("compiles", true)
}
