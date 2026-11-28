// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Drop.count has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Drop_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Drop<PassthroughSubject<Int, Oops>>) -> Int = { $0.count }
    _ = get
    r.record("compiles", true)
}
