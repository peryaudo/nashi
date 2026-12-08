// SPDX-License-Identifier: Apache-2.0
// A3: allObjects of an empty set: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_a3_allobjects_empty(_ r: Recorder) {
    r.record("count", NSSet().allObjects.count)
}
