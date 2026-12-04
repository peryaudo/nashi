// SPDX-License-Identifier: Apache-2.0
// V3: the Swift dictionary ["a": nil] as [String: Int?] bridged: the count and whether the value is NSNull.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_v3_bridged_optional_values(_ r: Recorder) {
    let swift: [String: Int?] = ["a": nil]
    let d = swift as NSDictionary
    r.record("count", d.count)
    r.record("is_null", d.object(forKey: str("a")) is NSNull)
}
