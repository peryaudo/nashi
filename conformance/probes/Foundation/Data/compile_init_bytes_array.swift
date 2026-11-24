// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(bytes:) with an Array of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_bytes_array(_ r: Recorder) {
    let f: (Array<UInt8>) -> Data = Data.init(bytes:)
    _ = f
    r.record("compiles", true)
}
