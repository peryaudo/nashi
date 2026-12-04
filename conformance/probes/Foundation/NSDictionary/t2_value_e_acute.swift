// SPDX-License-Identifier: Apache-2.0
// T2: description of a one-entry dictionary whose value is str("\u{E9}"): the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t2_value_e_acute(_ r: Recorder) {
    let d = native([("k", str("\u{E9}"))])
    r.record("text", d.description)
    r.record("utf16", Array(d.description.utf16).map { Int($0) })
}
