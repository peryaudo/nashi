// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Reduce.init(upstream:initial:nextPartialResult:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Reduce_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, String, @escaping (String, Int) -> String) -> Publishers.Reduce<PassthroughSubject<Int, Oops>, String> = Publishers.Reduce<PassthroughSubject<Int, Oops>, String>.init(upstream:initial:nextPartialResult:)
    _ = make
    r.record("compiles", true)
}
