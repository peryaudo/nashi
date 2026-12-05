// SPDX-License-Identifier: Apache-2.0
// E8: reverseObjectEnumerator() of an empty array: nextObject() and allObjects.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e8_reverse_empty(_ r: Recorder) {
    let e1 = NSArray().reverseObjectEnumerator()
    r.record("next_is_nil", e1.nextObject() == nil)
    let e2 = NSArray().reverseObjectEnumerator()
    r.record("all_count", e2.allObjects.count)
}
