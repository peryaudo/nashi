// SPDX-License-Identifier: Apache-2.0
// L5: objects(forKeys:notFoundMarker:) with no keys: the count of the result.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_l5_objects_forKeys_empty(_ r: Recorder) {
    let d = native([("a", num(1))])
    let result = d.objects(forKeys: [], notFoundMarker: NSNull())
    r.record("count", result.count)
}
