// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFileAccessIntent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFileAccessIntent(_ r: Recorder) {
    let type: AnyObject.Type = NSFileAccessIntent.self
    _ = type
    r.record("compiled", true)
}
