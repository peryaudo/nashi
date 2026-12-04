// SPDX-License-Identifier: Apache-2.0
// T4: description(withLocale: nil, indent: 1) of a nested dictionary: the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t4_indent_1_other(_ r: Recorder) {
    let d = native([("x", native([("y", str("z")), ("w", num(2))]))])
    r.record("text", d.description(withLocale: nil, indent: 1))
}
