// SPDX-License-Identifier: Apache-2.0
// P5: setValue(_:forKeyPath:) sets the last object.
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

func probe_Foundation_KVC_p5_set_path(_ r: Recorder) {
    let a = Node("a", child: Node("b"))
    a.setValue("z", forKeyPath: "child.name")
    r.record("child_name", a.child?.name)
    r.record("root_name", a.name)
}
