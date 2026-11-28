// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryContainsWhere.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryContainsWhere_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
