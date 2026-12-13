// SPDX-License-Identifier: Apache-2.0
// P1: a nil in the middle of a path.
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

func probe_Foundation_KVC_p1_nil_middle(_ r: Recorder) {
    let a = Node("a")
    r.record("is_nil", a.value(forKeyPath: "child.name") == nil)
}
