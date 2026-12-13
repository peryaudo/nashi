// SPDX-License-Identifier: Apache-2.0
// U1: the name of the protocol that the alias ObservableObject resolves to.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_type_name(_ r: Recorder) {
    r.record("describing", String(describing: (any ObservableObject).self))
    r.record("reflecting", String(reflecting: (any ObservableObject).self))
}
