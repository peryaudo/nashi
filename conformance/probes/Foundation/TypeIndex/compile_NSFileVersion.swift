// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFileVersion: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFileVersion(_ r: Recorder) {
    let type: AnyObject.Type = NSFileVersion.self
    _ = type
    r.record("compiled", true)
}
