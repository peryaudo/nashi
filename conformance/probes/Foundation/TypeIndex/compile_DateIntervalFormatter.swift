// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateIntervalFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateIntervalFormatter(_ r: Recorder) {
    let type: AnyObject.Type = DateIntervalFormatter.self
    _ = type
    r.record("compiled", true)
}
