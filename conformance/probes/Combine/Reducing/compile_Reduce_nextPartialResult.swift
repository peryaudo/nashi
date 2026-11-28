// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Reduce.nextPartialResult has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Reduce_nextPartialResult(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Reduce<PassthroughSubject<Int, Oops>, String>) -> ((String, Int) -> String) = { $0.nextPartialResult }
    _ = get
    r.record("compiles", true)
}
