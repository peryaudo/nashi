// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SwitchToLatest.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_SwitchToLatest_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>) -> PassthroughSubject<PassthroughSubject<String, Oops>, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
