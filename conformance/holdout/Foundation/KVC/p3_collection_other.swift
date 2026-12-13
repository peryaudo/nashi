// SPDX-License-Identifier: Apache-2.0
// B4: collection in the path with no nil.
import Foundation
import ProbeKit

private final class Node: NSObject {
    @objc var name: String?
    init(_ name: String?) { self.name = name }
}
private final class Many: NSObject {
    @objc var items: NSArray = [Node("x"), Node("y")]
}

func probe_Foundation_KVC_p3_collection_other(_ r: Recorder) {
    let h = Many()
    let a = h.value(forKeyPath: "items.name") as? NSArray
    r.record("count", a?.count)
    r.record("names", a?.compactMap { $0 as? String })
}
