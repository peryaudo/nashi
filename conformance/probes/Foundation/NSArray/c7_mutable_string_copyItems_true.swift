// SPDX-License-Identifier: Apache-2.0
// C7: copyItems: true with an NSMutableString element: whether the element is still mutable, and its text.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_c7_mutable_string_copyItems_true(_ r: Recorder) {
    let s = NSMutableString(string: "ab")
    let a = NSArray(array: [s], copyItems: true)
    let element = a.object(at: 0)
    r.record("mutable_string", (element as? NSObject)?.isKind(of: NSMutableString.self) ?? false)
    r.record("text", text(element))
}
