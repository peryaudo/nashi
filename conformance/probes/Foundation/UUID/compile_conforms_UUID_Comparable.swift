// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Comparable.
import Foundation
import ProbeKit

private func requiresUUIDComparable<T: Comparable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Comparable(_ r: Recorder) {
    r.record("compiles", requiresUUIDComparable(UUID()))
}
