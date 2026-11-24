// SPDX-License-Identifier: Apache-2.0
// Compile probe: append(contentsOf:) with any sequence of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_append_contentsOf_sequence(_ r: Recorder) {
    func call(_ d: inout Data, _ s: some Sequence<UInt8>) { d.append(contentsOf: s) }
    let f: (inout Data, AnySequence<UInt8>) -> Void = { call(&$0, $1) }
    _ = f
    r.record("compiles", true)
}
