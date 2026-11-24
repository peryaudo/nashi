// SPDX-License-Identifier: Apache-2.0
// last of an empty set is nil.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_last_empty(_ r: Recorder) {
    r.record("last", IndexSet().last)
}
