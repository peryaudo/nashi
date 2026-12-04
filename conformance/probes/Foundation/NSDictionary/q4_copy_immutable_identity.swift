// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSDictionary made with init(objects:forKeys:): whether it is the same object.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_q4_copy_immutable_identity(_ r: Recorder) {
    let d = native([("a", num(1))])
    let c = d.copy() as AnyObject
    r.record("identical", c === d)
}
