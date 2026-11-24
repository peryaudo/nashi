// SPDX-License-Identifier: Apache-2.0
// Compile probe: replaceSubrange(_:with:) with any collection of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_replaceSubrange_collection(_ r: Recorder) {
    func call(_ d: inout Data, _ range: Range<Data.Index>, _ c: some Collection<UInt8>) { d.replaceSubrange(range, with: c) }
    let f: (inout Data, Range<Data.Index>, AnyCollection<UInt8>) -> Void = { call(&$0, $1, $2) }
    _ = f
    r.record("compiles", true)
}
