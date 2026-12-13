// SPDX-License-Identifier: Apache-2.0
// Compile probe of RelativeDateTimeFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_RelativeDateTimeFormatter(_ r: Recorder) {
    let type: AnyObject.Type = RelativeDateTimeFormatter.self
    _ = type
    r.record("compiled", true)
}
