// SPDX-License-Identifier: Apache-2.0
// Compile probe of Progress: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Progress(_ r: Recorder) {
    let type: AnyObject.Type = Progress.self
    _ = type
    r.record("compiled", true)
}
