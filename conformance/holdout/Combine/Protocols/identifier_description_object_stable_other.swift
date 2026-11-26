// SPDX-License-Identifier: Apache-2.0
// Two identifiers of one object have the same text, those of two objects do not.
// The public set observes the same behavior with other inputs in identifier_description_object_stable.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_object_stable_other(_ r: Recorder) {
    final class Leaf {
        let tag = 3
    }
    let leaves = [Leaf(), Leaf()]
    let texts = leaves.map { CombineIdentifier($0).description }
    r.record("sameObject", texts[1] == CombineIdentifier(leaves[1]).description)
    r.record("otherObject", texts[0] == texts[1])
}
