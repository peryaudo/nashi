// SPDX-License-Identifier: Apache-2.0
// G8: firstObjectCommon(with:) of two arrays holding the same never-equal object: whether a result comes.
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

func probe_Foundation_NSArray_g8_firstObjectCommon_never_equal_self(_ r: Recorder) {
    let x = Fixed(false)
    let a = NSArray(array: [x])
    let b = NSArray(array: [x])
    r.record("found", a.firstObjectCommon(with: Array(b)) != nil)
}
