// SPDX-License-Identifier: Apache-2.0
// L8: the subscript with a key of type Any on an empty dictionary: nil or not.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l8_empty_subscript(_ r: Recorder) {
    let d = NSDictionary()
    let key: Any = str("a")
    r.record("is_nil", d[key] == nil)
}
