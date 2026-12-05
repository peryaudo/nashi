// SPDX-License-Identifier: Apache-2.0
// C9: NSArray(objects: 1, "a", 2.5, true): the count and, for each element, NSNumber or NSString, its value, and whether the last casts to Bool.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_c9_mixed_objects(_ r: Recorder) {
    let a = NSArray(objects: 1, "a", 2.5, true)
    r.record("count", a.count)
    r.record("is_number", (0..<a.count).map { a.object(at: $0) is NSNumber })
    r.record("is_string", (0..<a.count).map { a.object(at: $0) is NSString })
    r.record("int", int(a.object(at: 0)))
    r.record("text", text(a.object(at: 1)))
    r.record("double", (a.object(at: 2) as? NSNumber)?.doubleValue)
    r.record("last_as_bool", a.object(at: 3) as? Bool)
    r.record("last_int", int(a.object(at: 3)))
}
