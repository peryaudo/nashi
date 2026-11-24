// SPDX-License-Identifier: Apache-2.0
// Compile probe: endIndex is a read-only Data.Index.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_endIndex(_ r: Recorder) {
    let k: KeyPath<Data, Data.Index> = \Data.endIndex
    _ = k
    r.record("compiles", true)
}
