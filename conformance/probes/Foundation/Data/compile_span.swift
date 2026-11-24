// SPDX-License-Identifier: Apache-2.0
// Compile probe: span is a Span of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_span(_ r: Recorder) {
    let f: (Data) -> Int = { d in
        let s: Span<UInt8> = d.span
        return s.count
    }
    _ = f
    r.record("compiles", true)
}
