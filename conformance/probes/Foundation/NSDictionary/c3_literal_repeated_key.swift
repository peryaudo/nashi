// SPDX-License-Identifier: Apache-2.0
// C3: a dictionary literal typed NSDictionary with a repeated key: the count and the value. May end the process.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c3_literal_repeated_key(_ r: Recorder) {
    let d: NSDictionary = ["a": 1, "a": 2]
    r.record("count", d.count)
    r.record("value", int(d.object(forKey: str("a"))))
}
