// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_typealias_ReferenceType(_ r: Recorder) {
    let type: TimeZone.ReferenceType.Type = NSTimeZone.self
    _ = type
    r.record("compiled", true)
}
