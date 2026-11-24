// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Index is Int.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_Index(_ r: Recorder) {
    let a: (Data.Index) -> Int = { $0 }
    let b: (Int) -> Data.Index = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
