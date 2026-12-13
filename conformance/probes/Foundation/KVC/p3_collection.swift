// SPDX-License-Identifier: Apache-2.0
// B4: a key before the last names a collection.
import Foundation
import ProbeKit

private final class Node: NSObject {
    @objc var name: String?
    init(_ name: String?) { self.name = name }
}
private final class Many: NSObject {
    @objc var items: NSArray = [Node("a"), Node(nil), Node("c")]
}

func probe_Foundation_KVC_p3_collection(_ r: Recorder) {
    let h = Many()
    let v = h.value(forKeyPath: "items.name")
    let a = v as? NSArray
    r.record("is_array", v is NSArray)
    r.record("count", a?.count)
    r.record("names", a?.map { ($0 as? String) ?? ($0 is NSNull ? "<null>" : "?") })
}
