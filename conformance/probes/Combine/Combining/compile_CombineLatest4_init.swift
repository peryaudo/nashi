// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest4.init(_:_:_:_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_CombineLatest4_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>) -> Publishers.CombineLatest4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>> = Publishers.CombineLatest4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.init(_:_:_:_:)
    _ = make
    r.record("compiles", true)
}
