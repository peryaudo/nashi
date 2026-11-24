// SPDX-License-Identifier: Apache-2.0
// Compile probe: mutableBytes is a MutableRawSpan, read from a variable.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_mutableBytes(_ r: Recorder) {
    let f: (inout Data) -> Int = { d in
        let s: MutableRawSpan = d.mutableBytes
        return s.byteCount
    }
    _ = f
    r.record("compiles", true)
}
