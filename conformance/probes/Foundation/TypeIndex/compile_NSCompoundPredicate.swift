// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCompoundPredicate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSCompoundPredicate(_ r: Recorder) {
    let type: AnyObject.Type = NSCompoundPredicate.self
    _ = type
    r.record("compiled", true)
}
