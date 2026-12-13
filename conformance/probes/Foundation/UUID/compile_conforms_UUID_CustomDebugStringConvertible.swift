// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:CustomDebugStringConvertible.
import Foundation
import ProbeKit

private func requiresUUIDCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_CustomDebugStringConvertible(_ r: Recorder) {
    r.record("compiles", requiresUUIDCustomDebugStringConvertible(UUID()))
}
