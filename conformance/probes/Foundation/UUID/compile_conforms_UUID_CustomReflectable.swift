// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:CustomReflectable.
import Foundation
import ProbeKit

private func requiresUUIDCustomReflectable<T: CustomReflectable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_CustomReflectable(_ r: Recorder) {
    r.record("compiles", requiresUUIDCustomReflectable(UUID()))
}
