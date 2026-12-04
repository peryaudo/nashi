// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableDictionary(object:forKey:): whether the result is an NSMutableDictionary.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c10_object_forKey_mutable_class(_ r: Recorder) {
    let d = NSMutableDictionary(object: str("v"), forKey: str("k"))
    r.record("is_mutable", d.isKind(of: NSMutableDictionary.self))
    r.record("count", d.count)
}
