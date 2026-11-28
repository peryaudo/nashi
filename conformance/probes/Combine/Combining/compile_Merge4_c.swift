// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge4.c has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge4_c(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge4<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.c }
    _ = get
    r.record("compiles", true)
}
