// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(objects:) with four arguments of three kinds: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k9_objects_several_other(_ r: Recorder) {
    let a = NSArray(objects: "x", 7, "y", 0.5)
    r.record("count", a.count)
}
