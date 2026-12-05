// SPDX-License-Identifier: Apache-2.0
// G3: firstObject and lastObject of an empty array: whether each is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_g3_first_last_empty(_ r: Recorder) {
    let a = NSArray()
    r.record("first_is_nil", a.firstObject == nil)
    r.record("last_is_nil", a.lastObject == nil)
}
