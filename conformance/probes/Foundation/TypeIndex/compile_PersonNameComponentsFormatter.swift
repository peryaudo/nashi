// SPDX-License-Identifier: Apache-2.0
// Compile probe of PersonNameComponentsFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PersonNameComponentsFormatter(_ r: Recorder) {
    let type: AnyObject.Type = PersonNameComponentsFormatter.self
    _ = type
    r.record("compiled", true)
}
