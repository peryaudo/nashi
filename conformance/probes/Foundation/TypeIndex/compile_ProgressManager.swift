// SPDX-License-Identifier: Apache-2.0
// Compile probe of ProgressManager: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressManager(_ r: Recorder) {
    let type: AnyObject.Type = ProgressManager.self
    _ = type
    r.record("compiled", true)
}
