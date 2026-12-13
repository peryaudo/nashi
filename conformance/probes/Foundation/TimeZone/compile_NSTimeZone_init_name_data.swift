// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_init_name_data(_ r: Recorder) {
    let f: (String, Data?) -> NSTimeZone? = { NSTimeZone(name: $0, data: $1) }
    _ = f
    r.record("compiled", true)
}
