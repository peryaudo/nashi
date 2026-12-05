// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(objects: 1, "a", 2.5): the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k9_objects_several(_ r: Recorder) {
    let a = NSArray(objects: 1, "a", 2.5)
    r.record("count", a.count)
}
