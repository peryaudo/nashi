// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator == of two Data values.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_equal(_ r: Recorder) {
    let f: (Data, Data) -> Bool = (==)
    _ = f
    r.record("compiles", true)
}
