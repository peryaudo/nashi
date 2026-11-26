// SPDX-License-Identifier: Apache-2.0
// Two identifiers of one object are equal.
// The public set observes the same behavior with other inputs in identifier_object_same.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_object_same_other(_ r: Recorder) {
    final class Node {
        var next: Node?
    }
    let node = Node()
    node.next = Node()
    let first = CombineIdentifier(node)
    let second = CombineIdentifier(node as AnyObject)
    r.record("equal", first == second)
}
