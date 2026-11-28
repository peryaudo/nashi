// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip.a has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Zip_a(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Zip<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.a }
    _ = get
    r.record("compiles", true)
}
