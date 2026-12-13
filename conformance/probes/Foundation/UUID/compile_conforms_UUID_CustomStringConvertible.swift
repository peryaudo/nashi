// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:CustomStringConvertible.
import Foundation
import ProbeKit

private func requiresUUIDCustomStringConvertible<T: CustomStringConvertible>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_CustomStringConvertible(_ r: Recorder) {
    r.record("compiles", requiresUUIDCustomStringConvertible(UUID()))
}
