// SPDX-License-Identifier: Apache-2.0
// V3: Optional<Int>.none passed as the value of setObject(_:forKey:): whether the value read back is NSNull.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_v3_optional_none_setObject(_ r: Recorder) {
    let none: Int? = nil
    let m = NSMutableDictionary()
    m.setObject(none as Any, forKey: str("a"))
    r.record("count", m.count)
    r.record("is_null", m.object(forKey: str("a")) is NSNull)
}
