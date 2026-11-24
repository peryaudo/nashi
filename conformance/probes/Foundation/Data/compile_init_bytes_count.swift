// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(bytes:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_bytes_count(_ r: Recorder) {
    let f: (UnsafeRawPointer, Int) -> Data = Data.init(bytes:count:)
    _ = f
    r.record("compiles", true)
}
