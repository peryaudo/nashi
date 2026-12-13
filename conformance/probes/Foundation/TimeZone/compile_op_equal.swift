// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_op_equal(_ r: Recorder) {
    let f: (TimeZone, TimeZone) -> Bool = { $0 == $1 }
    _ = f
    r.record("compiled", true)
}
