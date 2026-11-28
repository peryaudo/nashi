// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FlatMap.transform has the documented type.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_FlatMap_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>) -> (Int) -> PassthroughSubject<String, Oops> = { $0.transform }
    _ = get
    r.record("compiles", true)
}
