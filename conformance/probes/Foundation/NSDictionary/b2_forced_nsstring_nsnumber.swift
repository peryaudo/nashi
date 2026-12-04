// SPDX-License-Identifier: Apache-2.0
// B2: an NSDictionary of NSString keys and NSNumber integers cast as! [NSString: NSNumber]: the count.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_b2_forced_nsstring_nsnumber(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2))])
    let swift = d as! [NSString: NSNumber]
    r.record("count", swift.count)
}
