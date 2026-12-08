// SPDX-License-Identifier: Apache-2.0
// C8: init(objects:) with 1, a, 2.5, true: count and how many members are numbers and strings.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c8_objects_mixed(_ r: Recorder) {
    let s = NSSet(objects: 1, "a", 2.5, true)
    r.record("count", s.count)
    r.record("numbers", s.allObjects.filter { $0 is NSNumber }.count)
    r.record("strings", s.allObjects.filter { $0 is NSString }.count)
}
