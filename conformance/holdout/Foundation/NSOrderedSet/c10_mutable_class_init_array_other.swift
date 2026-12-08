// SPDX-License-Identifier: Apache-2.0
// C10: the class of NSMutableOrderedSet(array:) with three strings.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c10_mutable_class_init_array_other(_ r: Recorder) {
    let m = NSMutableOrderedSet(array: ["x", "y", "z"])
    r.record("is_mutable", m.isKind(of: NSMutableOrderedSet.self))
}
