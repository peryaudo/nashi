// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.count, reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_count_other(_ r: Recorder) {
    let n: Int = NSSet().count
    _ = n
    r.record("compiled", true)
}
