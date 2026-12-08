// SPDX-License-Identifier: Apache-2.0
// C5: init(objects:count:) with a buffer of four distinct strings and count 2: count and members.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

func probe_Foundation_NSSet_c5_buffer_count_2_other(_ r: Recorder) {
    let objs: [AnyObject] = [str("w"), str("x"), str("y"), str("z")]
    let s = objs.withUnsafeBufferPointer { NSSet(objects: $0.baseAddress!, count: 2) }
    r.record("count", s.count)
    r.record("members", strs(s.allObjects))
}
