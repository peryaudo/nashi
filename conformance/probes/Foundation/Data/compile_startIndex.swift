// SPDX-License-Identifier: Apache-2.0
// Compile probe: startIndex is a read-only Data.Index.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_startIndex(_ r: Recorder) {
    let k: KeyPath<Data, Data.Index> = \Data.startIndex
    _ = k
    r.record("compiles", true)
}
