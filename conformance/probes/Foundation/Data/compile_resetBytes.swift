// SPDX-License-Identifier: Apache-2.0
// Compile probe: resetBytes(in:) with a Range of indexes is mutating.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_resetBytes(_ r: Recorder) {
    let f: (inout Data, Range<Data.Index>) -> Void = { $0.resetBytes(in: $1) }
    _ = f
    r.record("compiles", true)
}
