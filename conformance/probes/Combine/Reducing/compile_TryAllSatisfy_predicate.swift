// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryAllSatisfy.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryAllSatisfy_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryAllSatisfy<PassthroughSubject<Int, Oops>>) -> ((Int) throws -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
