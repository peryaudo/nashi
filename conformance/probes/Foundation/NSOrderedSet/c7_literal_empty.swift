// SPDX-License-Identifier: Apache-2.0
// C7: the empty literal typed as NSOrderedSet.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c7_literal_empty(_ r: Recorder) {
    let s: NSOrderedSet = []
    r.record("count", s.count)
}
