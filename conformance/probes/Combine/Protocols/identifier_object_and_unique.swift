// SPDX-License-Identifier: Apache-2.0
// An identifier of an object differs from one made by init().
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_object_and_unique(_ r: Recorder) {
    final class Box {}
    let box = Box()
    r.record("equal", CombineIdentifier(box) == CombineIdentifier())
}
