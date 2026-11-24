// SPDX-License-Identifier: Apache-2.0
// first of an empty set is nil.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_first_empty(_ r: Recorder) {
    r.record("first", IndexSet().first)
}
