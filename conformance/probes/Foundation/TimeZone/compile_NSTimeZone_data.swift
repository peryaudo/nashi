// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_data(_ r: Recorder) {
    let f: (NSTimeZone) -> Data = { $0.data }
    _ = f
    r.record("compiled", true)
}
