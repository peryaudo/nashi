// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Last.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Last_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Last<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
