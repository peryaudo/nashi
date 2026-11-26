// SPDX-License-Identifier: Apache-2.0
// Two identifiers of one object have the same text, those of two objects do not.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_object_stable(_ r: Recorder) {
    final class Box {}
    let a = Box()
    let b = Box()
    r.record("sameObject", CombineIdentifier(a).description == CombineIdentifier(a).description)
    r.record("otherObject", CombineIdentifier(a).description == CombineIdentifier(b).description)
}
