// SPDX-License-Identifier: Apache-2.0
// Compile probe: replaceSubrange(_:with:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_replaceSubrange_pointer_count(_ r: Recorder) {
    let f: (inout Data, Range<Data.Index>, UnsafeRawPointer, Int) -> Void = { $0.replaceSubrange($1, with: $2, count: $3) }
    _ = f
    r.record("compiles", true)
}
