// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MergeMany.publishers has the documented type.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_MergeMany_publishers(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.MergeMany<PassthroughSubject<Int, Oops>>) -> [PassthroughSubject<Int, Oops>] = { $0.publishers }
    _ = get
    r.record("compiles", true)
}
