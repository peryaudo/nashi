// SPDX-License-Identifier: Apache-2.0
// E2: enumerateKeysAndObjects(options: .reverse, using:): the number of calls, and whether the keys come in the reverse of options [].
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_e2_reverse(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    var forward: [String] = []
    d.enumerateKeysAndObjects(options: [], using: { k, _, _ in forward.append((k as? String) ?? "?") })
    var backward: [String] = []
    d.enumerateKeysAndObjects(options: .reverse, using: { k, _, _ in backward.append((k as? String) ?? "?") })
    r.record("calls", backward.count)
    r.record("is_reverse", backward == Array(forward.reversed()))
}
