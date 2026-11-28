// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SwitchToLatest.init(upstream:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_SwitchToLatest_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<PassthroughSubject<String, Oops>, Oops>) -> Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>> = Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
