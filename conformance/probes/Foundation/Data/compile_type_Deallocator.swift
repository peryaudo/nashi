// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Deallocator is a type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_type_Deallocator(_ r: Recorder) {
    let f: (Data.Deallocator) -> Data.Deallocator = { $0 }
    _ = f
    r.record("compiles", true)
}
