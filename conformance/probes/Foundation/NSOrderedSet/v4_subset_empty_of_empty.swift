// SPDX-License-Identifier: Apache-2.0
// V4: the empty set is a subset of the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_v4_subset_empty_of_empty(_ r: Recorder) {
    r.record("subset", NSOrderedSet().isSubset(of: NSOrderedSet()))
}
