// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip4.init(_:_:_:_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Zip4_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>) -> Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>> = Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.init(_:_:_:_:)
    _ = make
    r.record("compiles", true)
}
