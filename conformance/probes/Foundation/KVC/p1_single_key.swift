// SPDX-License-Identifier: Apache-2.0
// P1: a path of one key equals the key.
import Foundation
import ProbeKit

private final class Node: NSObject {
    @objc var name: String?
    @objc var n: NSNumber?
    @objc var child: Node?
    init(_ name: String? = nil, _ n: Int? = nil, child: Node? = nil) {
        self.name = name
        self.n = n.map { NSNumber(value: $0) }
        self.child = child
    }
}

func probe_Foundation_KVC_p1_single_key(_ r: Recorder) {
    let c = Node("c")
    let a = Node("a", child: c)
    r.record("same_object", a.value(forKeyPath: "child") as AnyObject? === c)
}
