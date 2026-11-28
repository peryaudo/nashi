// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryAllSatisfy.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryAllSatisfy_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryAllSatisfy<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
