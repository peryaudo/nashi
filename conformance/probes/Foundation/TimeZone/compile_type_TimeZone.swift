// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_type_TimeZone(_ r: Recorder) {
    let type: TimeZone.Type = TimeZone.self
    _ = type
    r.record("compiled", true)
}
