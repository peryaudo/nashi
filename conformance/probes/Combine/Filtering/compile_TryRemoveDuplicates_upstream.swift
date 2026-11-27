// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryRemoveDuplicates.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryRemoveDuplicates_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
