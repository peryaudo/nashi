// SPDX-License-Identifier: Apache-2.0
// Compile probe: makeIterator() returns a Data.Iterator.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_makeIterator(_ r: Recorder) {
    let f: (Data) -> Data.Iterator = { $0.makeIterator() }
    _ = f
    r.record("compiles", true)
}
