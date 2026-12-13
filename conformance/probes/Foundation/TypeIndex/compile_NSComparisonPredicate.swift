// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSComparisonPredicate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSComparisonPredicate(_ r: Recorder) {
    let type: AnyObject.Type = NSComparisonPredicate.self
    _ = type
    r.record("compiled", true)
}
