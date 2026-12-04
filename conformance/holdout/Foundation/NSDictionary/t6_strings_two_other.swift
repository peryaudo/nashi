// SPDX-License-Identifier: Apache-2.0
// T6: descriptionInStringsFileFormat of a dictionary of strings: the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t6_strings_two_other(_ r: Recorder) {
    let d = native([("m", str("one")), ("l", str("two")), ("n", str("three"))])
    r.record("text", d.descriptionInStringsFileFormat)
}
