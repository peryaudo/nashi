// SPDX-License-Identifier: Apache-2.0
// B6: an array of a struct of the probe cast to NSArray: count, element back as the struct, is NSObject.
import Foundation
import ProbeKit

/// A Swift struct of the probe's own with one Int field.
private struct Pair { let n: Int }

func probe_Foundation_NSArray_b6_struct_elements(_ r: Recorder) {
    let a = [Pair(n: 4), Pair(n: 5)] as NSArray
    r.record("count", a.count)
    r.record("field", (a.object(at: 1) as? Pair)?.n)
    r.record("is_nsobject", a.object(at: 0) is NSObject)
}
