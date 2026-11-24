// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case none.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_Deallocator_none(_ r: Recorder) {
    let v: Data.Deallocator = Data.Deallocator.none
    _ = v
    r.record("compiles", true)
}
