// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Hashable.
import Foundation
import ProbeKit

private func requiresUUIDHashable<T: Hashable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Hashable(_ r: Recorder) {
    r.record("compiles", requiresUUIDHashable(UUID()))
}
