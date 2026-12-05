// SPDX-License-Identifier: Apache-2.0
// K9: NSArray(objects:) with one argument: the count and the element.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_k9_objects_one(_ r: Recorder) {
    let a = NSArray(objects: "a")
    r.record("count", a.count)
    r.record("first", text(a.firstObject))
}
