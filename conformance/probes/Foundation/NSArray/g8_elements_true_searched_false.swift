// SPDX-License-Identifier: Apache-2.0
// G8: elements whose isEqual(_:) answers true, searched with an object whose isEqual(_:) answers false: found or not.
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

func probe_Foundation_NSArray_g8_elements_true_searched_false(_ r: Recorder) {
    let a = NSArray(array: [Fixed(true), Fixed(true)])
    r.record("found", a.index(of: Fixed(false)) != NSNotFound)
}
