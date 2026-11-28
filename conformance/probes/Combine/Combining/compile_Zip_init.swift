// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip.init(_:_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Zip_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>) -> Publishers.Zip<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>> = Publishers.Zip<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.init(_:_:)
    _ = make
    r.record("compiles", true)
}
