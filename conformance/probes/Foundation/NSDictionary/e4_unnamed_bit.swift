// SPDX-License-Identifier: Apache-2.0
// E4: enumerateKeysAndObjects with NSEnumerationOptions(rawValue: 1 << 20), a bit no constant names: the number of calls.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_e4_unnamed_bit(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    var calls = 0
    d.enumerateKeysAndObjects(options: NSEnumerationOptions(rawValue: 1 << 20), using: { _, _, _ in calls += 1 })
    r.record("calls", calls)
}
