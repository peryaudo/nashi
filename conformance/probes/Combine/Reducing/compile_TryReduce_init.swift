// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryReduce.init(upstream:initial:nextPartialResult:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryReduce_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, String, @escaping (String, Int) throws -> String) -> Publishers.TryReduce<PassthroughSubject<Int, Oops>, String> = Publishers.TryReduce<PassthroughSubject<Int, Oops>, String>.init(upstream:initial:nextPartialResult:)
    _ = make
    r.record("compiles", true)
}
