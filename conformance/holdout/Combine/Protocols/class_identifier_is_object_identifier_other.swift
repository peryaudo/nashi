// SPDX-License-Identifier: Apache-2.0
// Whether the identifier Combine gives a class instance is the one made from that object.
// The public set observes the same behavior with other inputs in class_identifier_is_object_identifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_class_identifier_is_object_identifier_other(_ r: Recorder) {
    final class Tagged: CustomCombineIdentifierConvertible {}
    let tagged = Tagged()
    r.record("equal", tagged.combineIdentifier == CombineIdentifier(tagged))
    r.record("sameText", tagged.combineIdentifier.description == CombineIdentifier(tagged).description)
}
