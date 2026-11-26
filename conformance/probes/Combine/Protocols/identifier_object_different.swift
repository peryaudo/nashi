// SPDX-License-Identifier: Apache-2.0
// Identifiers of two objects differ.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_object_different(_ r: Recorder) {
    final class Box {}
    let a = Box()
    let b = Box()
    r.record("equal", CombineIdentifier(a) == CombineIdentifier(b))
}
