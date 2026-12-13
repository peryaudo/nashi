// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:ReferenceConvertible.
import Foundation
import ProbeKit

private func requiresUUIDReferenceConvertible<T: ReferenceConvertible>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_ReferenceConvertible(_ r: Recorder) {
    r.record("compiles", requiresUUIDReferenceConvertible(UUID()))
}
