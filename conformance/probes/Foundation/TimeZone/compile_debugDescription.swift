// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_debugDescription(_ r: Recorder) {
    let f: (TimeZone) -> String = { $0.debugDescription }
    _ = f
    r.record("compiled", true)
}
