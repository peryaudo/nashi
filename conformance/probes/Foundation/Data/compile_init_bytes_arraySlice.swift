// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(bytes:) with an ArraySlice of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_bytes_arraySlice(_ r: Recorder) {
    let f: (ArraySlice<UInt8>) -> Data = Data.init(bytes:)
    _ = f
    r.record("compiles", true)
}
