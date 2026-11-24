// SPDX-License-Identifier: Apache-2.0
// Compile probe: mutableSpan is a MutableSpan of bytes, read from a variable.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_mutableSpan(_ r: Recorder) {
    let f: (inout Data) -> Int = { d in
        let s: MutableSpan<UInt8> = d.mutableSpan
        return s.count
    }
    _ = f
    r.record("compiles", true)
}
