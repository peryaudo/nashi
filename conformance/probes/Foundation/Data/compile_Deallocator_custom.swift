// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case custom(_:) carries a function of a pointer and a size.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_Deallocator_custom(_ r: Recorder) {
    let f: (@escaping (UnsafeMutableRawPointer, Int) -> Void) -> Data.Deallocator = Data.Deallocator.custom
    _ = f
    r.record("compiles", true)
}
