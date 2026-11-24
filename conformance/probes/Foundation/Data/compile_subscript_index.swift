// SPDX-License-Identifier: Apache-2.0
// Compile probe: the subscript with an index reads and writes a byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_subscript_index(_ r: Recorder) {
    let get: (Data, Data.Index) -> UInt8 = { $0[$1] }
    let set: (inout Data, Data.Index, UInt8) -> Void = { $0[$1] = $2 }
    _ = (get, set)
    r.record("compiles", true)
}
