// SPDX-License-Identifier: Apache-2.0
// V2: NSNull() as a value: the count, whether the value read back is NSNull, and allKeys(for: NSNull()).
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_v2_nsnull_value(_ r: Recorder) {
    let d = NSDictionary(objects: [NSNull(), num(1)], forKeys: [str("a"), str("b")])
    r.record("count", d.count)
    r.record("is_null", d.object(forKey: str("a")) is NSNull)
    r.record("keys_for_null", d.allKeys(for: NSNull()).compactMap { $0 as? String }.sorted())
}
