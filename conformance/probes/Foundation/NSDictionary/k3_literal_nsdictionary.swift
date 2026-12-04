// SPDX-License-Identifier: Apache-2.0
// K3: whether let d: NSDictionary = ["a": 1] builds; its count and value.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_k3_literal_nsdictionary(_ r: Recorder) {
    let d: NSDictionary = ["a": 1]
    r.record("count", d.count)
    r.record("value", int(d.object(forKey: str("a"))))
}
