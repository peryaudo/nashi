// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUnarchiver: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUnarchiver(_ r: Recorder) {
    let type: AnyObject.Type = NSUnarchiver.self
    _ = type
    r.record("compiled", true)
}
