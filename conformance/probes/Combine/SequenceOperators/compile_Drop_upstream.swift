// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Drop.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Drop_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Drop<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
