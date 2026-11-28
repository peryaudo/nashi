// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryComparison.areInIncreasingOrder has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryComparison_areInIncreasingOrder(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryComparison<PassthroughSubject<Int, Oops>>) -> ((Int, Int) throws -> Bool) = { $0.areInIncreasingOrder }
    _ = get
    r.record("compiles", true)
}
