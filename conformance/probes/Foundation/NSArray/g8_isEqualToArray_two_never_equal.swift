// SPDX-License-Identifier: Apache-2.0
// G8: two arrays of two distinct never-equal objects at the same index: isEqual(to:) and the calls each received.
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

func probe_Foundation_NSArray_g8_isEqualToArray_two_never_equal(_ r: Recorder) {
    let x = Fixed(false)
    let y = Fixed(false)
    let a = NSArray(array: [x])
    let b = NSArray(array: [y])
    r.record("isEqual_to", a.isEqual(to: Array(b)))
    r.record("calls", [x.calls, y.calls])
}
