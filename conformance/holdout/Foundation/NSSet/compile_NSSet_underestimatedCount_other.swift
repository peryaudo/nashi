// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.underestimatedCount, reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_underestimatedCount_other(_ r: Recorder) {
    let n: Int = NSSet().underestimatedCount
    _ = n
    r.record("compiled", true)
}
