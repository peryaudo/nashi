// SPDX-License-Identifier: Apache-2.0
// G8: an element whose isEqual(_:) always answers false, third of three, searched for with itself: contains(_:) and indexOfObjectIdentical(to:).
import Foundation
import ProbeKit

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

/// An object of the probe's own whose isEqual(_:) answers a fixed value.
private final class Fixed: NSObject {
    let answer: Bool
    init(_ answer: Bool) { self.answer = answer }
    override func isEqual(_ object: Any?) -> Bool { answer }
    override var hash: Int { 0 }
}

func probe_Foundation_NSArray_g8_never_equal_itself_other(_ r: Recorder) {
    let x = Fixed(false)
    let a = NSArray(array: [Fixed(false), Fixed(false), x])
    r.record("contains", a.contains(x))
    r.record("identical_index", found(a.indexOfObjectIdentical(to: x)))
}
