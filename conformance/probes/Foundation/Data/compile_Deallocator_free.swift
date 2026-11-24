// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case free.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_Deallocator_free(_ r: Recorder) {
    let v: Data.Deallocator = Data.Deallocator.free
    _ = v
    r.record("compiles", true)
}
