// SPDX-License-Identifier: Apache-2.0
// Compile probe: bytes is a RawSpan.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_bytes(_ r: Recorder) {
    let f: (Data) -> Int = { d in
        let s: RawSpan = d.bytes
        return s.byteCount
    }
    _ = f
    r.record("compiles", true)
}
