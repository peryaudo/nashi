// SPDX-License-Identifier: Apache-2.0
// contains(_:) is false on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_empty_set(_ r: Recorder) {
    r.record("contains", IndexSet().contains(0))
}
