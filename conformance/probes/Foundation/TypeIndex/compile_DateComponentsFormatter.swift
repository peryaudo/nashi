// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateComponentsFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateComponentsFormatter(_ r: Recorder) {
    let type: AnyObject.Type = DateComponentsFormatter.self
    _ = type
    r.record("compiled", true)
}
