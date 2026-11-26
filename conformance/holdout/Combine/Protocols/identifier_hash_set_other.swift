// SPDX-License-Identifier: Apache-2.0
// Identifiers of one object are one member of a set.
// The public set observes the same behavior with other inputs in identifier_hash_set.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_hash_set_other(_ r: Recorder) {
    final class Box {}
    let boxes = [Box(), Box(), Box()]
    var set: Set<CombineIdentifier> = []
    for _ in 0..<3 {
        for box in boxes { set.insert(CombineIdentifier(box)) }
    }
    r.record("count", set.count)
    r.record("containsA", set.contains(CombineIdentifier(boxes[0])))
}
