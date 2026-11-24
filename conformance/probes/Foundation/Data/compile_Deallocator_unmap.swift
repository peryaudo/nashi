// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case unmap.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_Deallocator_unmap(_ r: Recorder) {
    let v: Data.Deallocator = Data.Deallocator.unmap
    _ = v
    r.record("compiles", true)
}
