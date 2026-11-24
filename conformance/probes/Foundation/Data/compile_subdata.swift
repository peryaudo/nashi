// SPDX-License-Identifier: Apache-2.0
// Compile probe: subdata(in:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_subdata(_ r: Recorder) {
    let f: (Data, Range<Data.Index>) -> Data = { $0.subdata(in: $1) }
    _ = f
    r.record("compiles", true)
}
