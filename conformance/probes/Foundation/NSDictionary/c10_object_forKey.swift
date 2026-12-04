// SPDX-License-Identifier: Apache-2.0
// C10: init(object:forKey:) with "v" and "k": the count and the value.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c10_object_forKey(_ r: Recorder) {
    let d = NSDictionary(object: str("v"), forKey: str("k"))
    r.record("count", d.count)
    r.record("value", d.object(forKey: str("k")) as? String)
}
