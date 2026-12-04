// SPDX-License-Identifier: Apache-2.0
// L2: a precomposed key looked up with its decomposed form (native, Swift String): found or not.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l2_native_string(_ r: Recorder) {
    let d = NSMutableDictionary()
    d.setObject(num(1), forKey: str("\u{E9}"))
    let v = d.object(forKey: "e\u{301}" as String)
    r.record("found", v != nil)
}
