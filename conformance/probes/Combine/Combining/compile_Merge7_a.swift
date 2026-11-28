// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge7.a has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge7_a(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge7<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.a }
    _ = get
    r.record("compiles", true)
}
