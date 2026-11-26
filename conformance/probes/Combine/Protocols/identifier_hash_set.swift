// SPDX-License-Identifier: Apache-2.0
// Identifiers of one object are one member of a set.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_hash_set(_ r: Recorder) {
    final class Box {}
    let a = Box()
    let b = Box()
    let set: Set<CombineIdentifier> = [CombineIdentifier(a), CombineIdentifier(a), CombineIdentifier(b)]
    r.record("count", set.count)
    r.record("containsA", set.contains(CombineIdentifier(a)))
}
