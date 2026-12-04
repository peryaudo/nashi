// SPDX-License-Identifier: Apache-2.0
// L5: objects(forKeys:notFoundMarker:) with keys ["a", "x", "a"] on {"a": 1} and a marker of its own
// identity (a new NSObject): the elements and whether the not-found element is the marker passed.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l5_objects_forKeys_marker(_ r: Recorder) {
    let d = native([("a", num(1))])
    let marker: AnyObject = NSObject()
    let result = d.objects(forKeys: [str("a"), str("x"), str("a")], notFoundMarker: marker)
    r.record("count", result.count)
    r.record("values", result.map { int($0) })
    r.record("is_marker", result.map { ($0 as AnyObject) === marker })
    r.record("is_null", result.map { $0 is NSNull })
}
