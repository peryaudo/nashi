// SPDX-License-Identifier: Apache-2.0
// Compile probe: append(_:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_append_pointer_count(_ r: Recorder) {
    let f: (inout Data, UnsafePointer<UInt8>, Int) -> Void = { $0.append($1, count: $2) }
    _ = f
    r.record("compiles", true)
}
