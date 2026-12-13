// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArchiver: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSArchiver(_ r: Recorder) {
    let type: AnyObject.Type = NSArchiver.self
    _ = type
    r.record("compiled", true)
}
