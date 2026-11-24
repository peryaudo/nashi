// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case virtualMemory.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_Deallocator_virtualMemory(_ r: Recorder) {
    let v: Data.Deallocator = Data.Deallocator.virtualMemory
    _ = v
    r.record("compiles", true)
}
