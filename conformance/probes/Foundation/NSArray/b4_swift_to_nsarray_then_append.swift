// SPDX-License-Identifier: Apache-2.0
// B4: a Swift var array cast to NSArray, then appended to: the NSArray's count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b4_swift_to_nsarray_then_append(_ r: Recorder) {
    var s = ["a", "b", "c"]
    let a = s as NSArray
    s.append("d")
    r.record("count", a.count)
    r.record("swift_count", s.count)
}
