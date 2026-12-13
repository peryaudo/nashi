// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_description(_ r: Recorder) {
    let f: (TimeZone) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
