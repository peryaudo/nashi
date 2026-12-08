// SPDX-License-Identifier: Apache-2.0
// G8: two arrays holding the same never-equal object: isEqual(to:) and isEqual(_:) in both directions.
import Foundation
import ProbeKit

/// An object of the probe's own whose isEqual(_:) answers a fixed value and which counts its calls.
private final class Fixed: NSObject {
    let answer: Bool
    var calls = 0
    init(_ answer: Bool) { self.answer = answer }
    override func isEqual(_ object: Any?) -> Bool { calls += 1; return answer }
    override var hash: Int { 0 }
}

func probe_Foundation_NSArray_g8_isEqualToArray_never_equal_self(_ r: Recorder) {
    let x = Fixed(false)
    let a = NSArray(array: [x])
    let b = NSArray(array: [x])
    r.record("isEqual_to", a.isEqual(to: Array(b)))
    r.record("isEqual_object", a.isEqual(b))
    r.record("isEqual_object_reverse", b.isEqual(a))
    r.record("element_calls", x.calls)
}
