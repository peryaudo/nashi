// SPDX-License-Identifier: Apache-2.0
// P5: setting a number through a path.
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

func probe_Foundation_KVC_p5_set_path_other(_ r: Recorder) {
    let a = Node("a", 1, child: Node("b", 2))
    a.setValue(NSNumber(value: 9), forKeyPath: "child.n")
    r.record("child_n", a.child?.n?.intValue)
    r.record("root_n", a.n?.intValue)
}
