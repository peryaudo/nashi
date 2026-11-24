// SPDX-License-Identifier: Apache-2.0
// Compile probe: index(after:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_index_after(_ r: Recorder) {
    let f: (Data, Data.Index) -> Data.Index = { $0.index(after: $1) }
    _ = f
    r.record("compiles", true)
}
