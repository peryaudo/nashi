// SPDX-License-Identifier: Apache-2.0
// C8: init(objects:count:) over ["u", "v", "v", "w"] with count 3.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

/// Calls body with a C array of the given objects.
private func withC<T>(_ a: [AnyObject], _ body: (UnsafePointer<AnyObject>?) -> T) -> T {
    a.withUnsafeBufferPointer { body($0.baseAddress) }
}

func probe_Foundation_NSOrderedSet_c8_objects_count_3_other(_ r: Recorder) {
    let objs: [AnyObject] = ["u", "v", "v", "w"].map { NSString(string: $0) }
    let s = withC(objs) { (p: UnsafePointer<AnyObject>?) -> NSOrderedSet in NSOrderedSet(objects: p, count: 3) }
    r.record("members", mem(s))
}
