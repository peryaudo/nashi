// SPDX-License-Identifier: Apache-2.0
// Two identifiers of one object are equal.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_object_same(_ r: Recorder) {
    final class Box {}
    let box = Box()
    r.record("equal", CombineIdentifier(box) == CombineIdentifier(box))
}
