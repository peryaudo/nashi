// SPDX-License-Identifier: Apache-2.0
// P1: a path through three objects.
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

func probe_Foundation_KVC_p1_three_levels(_ r: Recorder) {
    let a = Node("a", child: Node("b", child: Node("c", 3)))
    r.record("a_b_name", a.value(forKeyPath: "child.name") as? String)
    r.record("a_b_c_n", a.value(forKeyPath: "child.child.n") as? Int)
}
