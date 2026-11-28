// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge8.h has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge8_h(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.h }
    _ = get
    r.record("compiles", true)
}
