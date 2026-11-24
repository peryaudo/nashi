// SPDX-License-Identifier: Apache-2.0
// Compile probe: append(_:) with an UnsafeBufferPointer of any element type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_append_buffer(_ r: Recorder) {
    func call<SourceType>(_ d: inout Data, _ b: UnsafeBufferPointer<SourceType>) { d.append(b) }
    let f: (inout Data, UnsafeBufferPointer<Double>) -> Void = { call(&$0, $1) }
    _ = f
    r.record("compiles", true)
}
