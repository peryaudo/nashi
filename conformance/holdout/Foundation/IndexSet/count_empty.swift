// SPDX-License-Identifier: Apache-2.0
// count of an empty set is zero.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_empty(_ r: Recorder) {
    r.record("count", IndexSet().count)
}
