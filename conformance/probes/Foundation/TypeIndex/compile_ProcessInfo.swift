// SPDX-License-Identifier: Apache-2.0
// Compile probe of ProcessInfo: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProcessInfo(_ r: Recorder) {
    let type: AnyObject.Type = ProcessInfo.self
    _ = type
    r.record("compiled", true)
}
