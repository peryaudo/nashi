// SPDX-License-Identifier: Apache-2.0
// Compile probe: range(of:options:in:), the options and the range defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_range_of(_ r: Recorder) {
    let f: (Data, Data, Data.SearchOptions, Range<Data.Index>?) -> Range<Data.Index>? = { $0.range(of: $1, options: $2, in: $3) }
    let g: (Data, Data) -> Range<Data.Index>? = { $0.range(of: $1) }
    _ = (f, g)
    r.record("compiles", true)
}
