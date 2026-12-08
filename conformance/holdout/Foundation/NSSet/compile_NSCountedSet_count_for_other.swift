// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.count(for:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_count_for_other(_ r: Recorder) {
    let n: Int = NSCountedSet(capacity: 0).count(for: NSNumber(value: 4))
    _ = n
    r.record("compiled", true)
}
