// SPDX-License-Identifier: Apache-2.0
// Compile probe: append(_:) with a Data is mutating.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_append_data(_ r: Recorder) {
    let f: (inout Data, Data) -> Void = { $0.append($1) }
    _ = f
    r.record("compiles", true)
}
