// SPDX-License-Identifier: Apache-2.0
// Compile probe: replaceSubrange(_:with:) with an UnsafeBufferPointer of any element type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_replaceSubrange_buffer(_ r: Recorder) {
    func call<SourceType>(_ d: inout Data, _ range: Range<Data.Index>, _ b: UnsafeBufferPointer<SourceType>) { d.replaceSubrange(range, with: b) }
    let f: (inout Data, Range<Data.Index>, UnsafeBufferPointer<Double>) -> Void = { call(&$0, $1, $2) }
    _ = f
    r.record("compiles", true)
}
