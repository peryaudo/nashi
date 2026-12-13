// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Equatable.
import Foundation
import ProbeKit

private func requiresUUIDEquatable<T: Equatable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Equatable(_ r: Recorder) {
    r.record("compiles", requiresUUIDEquatable(UUID()))
}
