// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Indices is Range<Int>.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_Indices(_ r: Recorder) {
    let a: (Data.Indices) -> Range<Int> = { $0 }
    let b: (Data) -> Range<Int> = { $0.indices }
    _ = (a, b)
    r.record("compiles", true)
}
