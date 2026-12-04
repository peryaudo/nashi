// SPDX-License-Identifier: Apache-2.0
// C6: init(dictionary:copyItems: true) with values of the probe's own copyable class: copies per value, identity.
import Foundation
import ProbeKit

/// A value that counts its copies; copy(with:) answers a new instance.
private final class Value: NSObject, NSCopying {
    let id: Int
    var copies = 0
    init(_ id: Int) { self.id = id }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return Value(id)
    }
}

func probe_Foundation_NSDictionary_c6_copyitems_true_other(_ r: Recorder) {
    let values = (0..<3).map { Value($0) }
    var source: [AnyHashable: Any] = [:]
    for v in values { source["k\(v.id)"] = v }
    let d = NSDictionary(dictionary: source, copyItems: true)
    r.record("copies", values.map { $0.copies })
    r.record("identical", values.map { v in (d.object(forKey: "k\(v.id)") as AnyObject?) === v })
}
