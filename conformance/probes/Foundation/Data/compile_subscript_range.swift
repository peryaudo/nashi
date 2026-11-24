// SPDX-License-Identifier: Apache-2.0
// Compile probe: the subscript with a Range of indexes reads and writes a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_subscript_range(_ r: Recorder) {
    let get: (Data, Range<Data.Index>) -> Data = { $0[$1] }
    let set: (inout Data, Range<Data.Index>, Data) -> Void = { $0[$1] = $2 }
    _ = (get, set)
    r.record("compiles", true)
}
