// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CollectByCount.init(upstream:count:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_CollectByCount_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, Int) -> Publishers.CollectByCount<PassthroughSubject<Int, Oops>> = Publishers.CollectByCount<PassthroughSubject<Int, Oops>>.init(upstream:count:)
    _ = make
    r.record("compiles", true)
}
