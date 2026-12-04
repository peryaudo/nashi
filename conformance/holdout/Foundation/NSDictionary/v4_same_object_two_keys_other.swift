// SPDX-License-Identifier: Apache-2.0
// V4: one object stored under several keys: whether each value read back is that object.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_v4_same_object_two_keys_other(_ r: Recorder) {
    let value = NSMutableString(string: "v")
    let keys: [String] = ["p", "q", "s"]
    let d = NSDictionary(objects: keys.map { _ in value }, forKeys: keys.map { str($0) })
    let back = keys.map { d.object(forKey: str($0)) as AnyObject? }
    r.record("identical", back.map { $0 === value })
    r.record("same_as_each_other", back.allSatisfy { $0 === back[0] })
}
