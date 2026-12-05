// SPDX-License-Identifier: Apache-2.0
// E7: objectEnumerator() of an empty array: nextObject() nil at once, and allObjects empty.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e7_objectEnumerator_empty(_ r: Recorder) {
    let e1 = NSArray().objectEnumerator()
    r.record("next_is_nil", e1.nextObject() == nil)
    let e2 = NSArray().objectEnumerator()
    r.record("all_count", e2.allObjects.count)
}
