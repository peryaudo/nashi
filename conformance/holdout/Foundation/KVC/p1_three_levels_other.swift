// SPDX-License-Identifier: Apache-2.0
// P1: a path through two objects.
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

func probe_Foundation_KVC_p1_three_levels_other(_ r: Recorder) {
    let a = Node("x", 1, child: Node("y", 2))
    r.record("n", a.value(forKeyPath: "child.n") as? Int)
    r.record("name", a.value(forKeyPath: "name") as? String)
}
