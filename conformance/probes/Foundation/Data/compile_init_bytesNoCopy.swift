// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(bytesNoCopy:count:deallocator:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_bytesNoCopy(_ r: Recorder) {
    let f: (UnsafeMutableRawPointer, Int, Data.Deallocator) -> Data = Data.init(bytesNoCopy:count:deallocator:)
    _ = f
    r.record("compiles", true)
}
