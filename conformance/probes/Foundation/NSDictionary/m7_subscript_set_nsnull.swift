// SPDX-License-Identifier: Apache-2.0
// M7: the Any subscript of NSMutableDictionary set to NSNull(): the count and whether the value is NSNull.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m7_subscript_set_nsnull(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key: Any = str("a")
    m[key] = NSNull()
    r.record("count", m.count)
    r.record("is_null", m.object(forKey: str("a")) is NSNull)
}
