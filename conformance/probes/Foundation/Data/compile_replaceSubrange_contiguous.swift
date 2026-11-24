// SPDX-License-Identifier: Apache-2.0
// Compile probe: replaceSubrange(_:with:) with contiguous bytes that are a collection of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_replaceSubrange_contiguous(_ r: Recorder) {
    func call(_ d: inout Data, _ range: Range<Data.Index>, _ c: some ContiguousBytes & Collection<UInt8>) { d.replaceSubrange(range, with: c) }
    let f: (inout Data, Range<Data.Index>, [UInt8]) -> Void = { call(&$0, $1, $2) }
    _ = f
    r.record("compiles", true)
}
