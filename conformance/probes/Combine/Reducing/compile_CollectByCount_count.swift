// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CollectByCount.count has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_CollectByCount_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.CollectByCount<PassthroughSubject<Int, Oops>>) -> Int = { $0.count }
    _ = get
    r.record("compiles", true)
}
