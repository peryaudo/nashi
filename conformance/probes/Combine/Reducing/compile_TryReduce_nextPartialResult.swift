// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryReduce.nextPartialResult has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryReduce_nextPartialResult(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryReduce<PassthroughSubject<Int, Oops>, String>) -> ((String, Int) throws -> String) = { $0.nextPartialResult }
    _ = get
    r.record("compiles", true)
}
