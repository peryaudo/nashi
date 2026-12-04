// SPDX-License-Identifier: Apache-2.0
// L8: object(forKey:) on an empty dictionary: nil or not.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l8_empty_object_forKey(_ r: Recorder) {
    let d = NSDictionary()
    r.record("is_nil", d.object(forKey: str("a")) == nil)
}
