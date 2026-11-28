// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Merge8.init(_:_:_:_:_:_:_:_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Merge8_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>) -> Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>> = Publishers.Merge8<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>.init(_:_:_:_:_:_:_:_:)
    _ = make
    r.record("compiles", true)
}
