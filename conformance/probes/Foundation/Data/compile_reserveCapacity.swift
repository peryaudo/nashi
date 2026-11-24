// SPDX-License-Identifier: Apache-2.0
// Compile probe: reserveCapacity(_:) is mutating.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_reserveCapacity(_ r: Recorder) {
    let f: (inout Data, Int) -> Void = { $0.reserveCapacity($1) }
    _ = f
    r.record("compiles", true)
}
