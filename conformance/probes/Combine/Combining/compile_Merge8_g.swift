// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge8.g has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge8_g(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.g }
    _ = get
    r.record("compiles", true)
}
