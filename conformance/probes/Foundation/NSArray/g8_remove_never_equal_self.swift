// SPDX-License-Identifier: Apache-2.0
// G8: NSMutableArray holding a never-equal object: remove(_:) with itself, the count after.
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

func probe_Foundation_NSArray_g8_remove_never_equal_self(_ r: Recorder) {
    let x = Fixed(false)
    let a = NSMutableArray(array: [x])
    a.remove(x)
    r.record("count", a.count)
}
