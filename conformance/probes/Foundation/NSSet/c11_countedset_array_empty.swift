// SPDX-License-Identifier: Apache-2.0
// C11: NSCountedSet(array:) with an empty array: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c11_countedset_array_empty(_ r: Recorder) {
    let s = NSCountedSet(array: [])
    r.record("count", s.count)
}
