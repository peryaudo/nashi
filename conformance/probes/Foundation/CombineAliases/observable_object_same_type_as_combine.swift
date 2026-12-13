// SPDX-License-Identifier: Apache-2.0
// U1: whether Foundation.ObservableObject and Combine.ObservableObject are one protocol.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_same_type_as_combine(_ r: Recorder) {
    let foundation: Any.Type = (any Foundation.ObservableObject).self
    let combine: Any.Type = (any Combine.ObservableObject).self
    r.record("equal", foundation == combine)
    r.record("same_identifier", ObjectIdentifier(foundation) == ObjectIdentifier(combine))
}
