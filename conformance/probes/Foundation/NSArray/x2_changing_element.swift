// SPDX-License-Identifier: Apache-2.0
// X2: an array holding an NSMutableString ab, after append(c): text, contains, index(of:), isEqual(to:) a deep copy taken before.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_x2_changing_element(_ r: Recorder) {
    let s = NSMutableString(string: "ab")
    let a = NSArray(array: [s])
    let before = NSArray(array: [s], copyItems: true)
    s.append("c")
    r.record("text", text(a.object(at: 0)))
    r.record("contains_abc", a.contains("abc"))
    r.record("ab_not_found", a.index(of: "ab") == NSNotFound)
    r.record("equal_before", a.isEqual(to: before as! [Any]))
}
