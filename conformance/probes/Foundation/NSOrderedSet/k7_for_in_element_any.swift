// SPDX-License-Identifier: Apache-2.0
// K: whether the element of `for x in s` is an Any that can be assigned to an Any.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k7_for_in_element_any(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        for x in s {
            let y: Any = x
            _ = y as? String
        }
    }
    _ = f
    r.record("compiled", true)
}
