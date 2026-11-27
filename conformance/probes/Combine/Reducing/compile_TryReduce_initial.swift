// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryReduce.initial has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryReduce_initial(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryReduce<PassthroughSubject<Int, Oops>, String>) -> String = { $0.initial }
    _ = get
    r.record("compiles", true)
}
