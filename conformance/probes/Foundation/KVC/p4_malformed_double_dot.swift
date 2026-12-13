// SPDX-License-Identifier: Apache-2.0
// P4: the malformed key path "child..name"; the call is last and may end the process.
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

func probe_Foundation_KVC_p4_malformed_double_dot(_ r: Recorder) {
    let a = Node("a", child: Node("b"))
    r.record("before", a.name)
    r.record("result_is_nil", a.value(forKeyPath: "child..name") == nil)
}
