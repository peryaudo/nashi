// SPDX-License-Identifier: Apache-2.0
// C2: init(array:) with an empty array.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c2_array_empty(_ r: Recorder) {
    let s = NSOrderedSet(array: [])
    r.record("count", s.count)
}
