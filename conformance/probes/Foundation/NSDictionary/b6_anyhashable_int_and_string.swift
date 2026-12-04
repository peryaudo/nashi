// SPDX-License-Identifier: Apache-2.0
// B6: [AnyHashable: Any] with the keys 1 and "1" bridged: the count and both lookups.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b6_anyhashable_int_and_string(_ r: Recorder) {
    let swift: [AnyHashable: Any] = [1: "int", "1": "string"]
    let d = swift as NSDictionary
    r.record("count", d.count)
    r.record("number", d.object(forKey: num(1)) as? String)
    r.record("string", d.object(forKey: str("1")) as? String)
}
