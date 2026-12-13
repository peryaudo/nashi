// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPredicate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPredicate(_ r: Recorder) {
    let type: AnyObject.Type = NSPredicate.self
    _ = type
    r.record("compiled", true)
}
